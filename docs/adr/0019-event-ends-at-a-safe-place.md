# ADR-0019: An Event ends at a safe place when the phone reports arriving there and the watch agrees

- **Status:** Proposed
- **Date:** 2026-12-02

## Context
Plan 2.1 asks for Event mode to last 2 h, 4 h or "until home", and to disarm when the timer ends or the owner arrives at a safe place. Gate 2 checks "Event mode auto-disarms at home" 10 times out of 10. #69 and #73 built the timed part.

Safe places are marked on the iPhone and watched there with `CLMonitor` (ADR-0012). The watch owns the session, and the phone has no message that disarms it (ADR-0008), because a thief holding the phone must not be able to switch protection off. ADR-0012 left "until home" open for that reason.

This decision was made by the agent while the owner was away, on the owner's instruction to keep implementing. The owner can change it.

## Decision
1. **The phone reports a fact, not a command.** When `CLMonitor` reports the phone inside a safe place, the phone adds the time it entered (`safePlaceArrivedAt`, seconds since 1970, the region event's own date) to the application context it already publishes. When it has left every safe place, the key is removed. The context doesn't say which place, and it carries no coordinates.
2. **The watch decides.** A running Event ends when both of these are true:
   - the arrival is later than the Event's start;
   - `PTPStateMachine.canEndEvent` is true: the watch is Armed, it has heard from the phone since arming, restarting or waking, and no out-of-range verdict is pending.

   So the watch must hear the phone with no out-of-range verdict. That is not proof of distance: in Bluetooth-only mode a signal between `farRSSI` and `nearRSSI`, or the quiet spell after "I have it", leaves no verdict with the phone some metres away. A thief would still need the phone inside one of the owner's safe places while the watch hears it, so it can't be used to switch protection off. A Warning or an Alarm is never ended this way (ADR-0007 decision 4). If the check fails, the watch tries again on each tick while the phone stays inside, and the decision is `PTPStateMachine.endsEventAtSafePlace`, tested in `PTPCore`.
3. **"Until home" is an Event with a cap.** It is offered on the watch and on the phone next to 2 h and 4 h. It ends at a safe place or at `DetectionConfig.eventUntilHomeLimit` (12 h), whichever comes first, so protection never runs unbounded. Timed Events also end at a safe place.
4. **Normal mode is unchanged.** The plan asks for auto-disarm only for Event mode.
5. **The context is the transport.** WatchConnectivity delivers the latest application context in the background and again when the watch app starts, so an arrival made while the watch app was suspended still arrives. An arrival from before the Event started is ignored, and one the phone has since left is gone from the context, so a late delivery can't end an Event away from home.

Rejected options:
- **The watch watching safe places itself.** It would need the places' coordinates on the watch and its own location permission, for the same result.
- **A disarm message from the phone.** ADR-0008 rules it out.

## Consequences
- The arrival time comes from the phone's clock and the Event start from the watch's. Both follow network time; a skew of a few seconds only matters if the owner starts an Event within seconds of arriving home.
- If the owner starts an Event while already inside a safe place, a later relaunch of the phone app can report that place again with a new date, which ends the Event. The owner is at a safe place, so this is acceptable.
- Without location permission or safe places, "until home" ends at its 12 h cap. Gate 2's "app still works if location is refused" holds, because timed Events and manual arming are unchanged.
- The arrival reaches the watch while the iPhone app's process is alive, which is the usual case after it has been opened. If iOS had ended the app, a region event relaunches it in the background without its screen, and the link isn't started there: starting it early would hand queued "I have it" entries to callbacks not yet set. The arrival is then sent the next time the app opens, and until then the Event runs to its end or cap. Revisit by moving the link out of the view.
- A new value crosses the link: the time of the last safe-place arrival (`docs/PRIVACY.md`).
- Revisit if a safe place should also end Normal mode, or if the cap should become a setting.
