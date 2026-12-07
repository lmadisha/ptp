# Implementation Plan

PTP — Phone Theft Prevention is an iPhone + Apple Watch app. It alerts the owner within seconds when their phone is separated from their wrist, and gets them to Find My's Mark as Lost fast.

- **Timeline:** about 12 weeks, one developer, part-time.
- **Rule:** no phase starts until the previous phase's gate passes. If a gate fails, re-plan; don't push on.

| Phase | Weeks | Outcome | Gate |
|---|---|---|---|
| 0. Setup and feasibility spike | 1–2 | Repo, targets, and a measured answer to "can the watch stay armed?" | Watch stays armed 2+ h and uses under 15% battery in 4 h |
| 1. Core detection | 3–6 | Working detection, state machine, alarm on watch | Alert within 5 s; under 1 false alarm per week |
| 2. Arming, response and settings | 7–9 | Event mode, new-area prompt, risky regulars, siren, Mark as Lost hand-off | Alert to Mark as Lost in under 15 s across 10 drills |
| 3. Beta and launch | 10–12 | TestFlight beta, App Store submission | App Review approves background runtime use |

---

## Phase 0 — Setup and feasibility spike (weeks 1–2)

**Goal:** prove the riskiest assumption before writing product code. Can a watch app keep measuring distance to the iPhone in the background, and at what battery cost?

### 0.1 Repo and project setup
- [x] Create the Xcode project with these targets:
  - `PTPApp` (iOS)
  - `PTPWatch` (watchOS)
  - `PTPLiveActivity` (widget extension)
- [x] Create a local Swift package `PTPCore`. It holds models, the detection engine and the state machine, with no UIKit, SwiftUI or watch imports, so it can be unit-tested.
- [x] Set up an App Group shared by the app and the Live Activity.
- [x] Add capabilities and Info.plist keys:
  - Nearby Interaction usage description
  - Background modes: audio (siren), location updates (Phase 2)
  - Live Activities enabled (started locally, no push server)
- [x] Set up CI: build both targets and run `PTPCore` tests on every push (GitHub Actions or Xcode Cloud).
- [x] Set minimum versions: iOS 18.4, watchOS 11 (see ADR-0004).

### 0.2 Distance spike
- [x] Exchange discovery tokens between phone and watch over WatchConnectivity.
- [x] Run an `NISession` on both devices and show live distance on each screen.
- [x] Start a Live Activity on iPhone. Confirm ranging keeps going when the app is backgrounded and the phone is locked. (Owner's report, not timed.)
- [x] On the watch, test keeping the app alive with (the runtime session was confirmed on the device; the workout fallback was not tested):
  1. a `WKExtendedRuntimeSession` (try each session type that fits)
  2. an `HKWorkoutSession`, as the fallback, and note the App Review risk
- [x] Add a Bluetooth heartbeat (one packet per second) as a second signal.

### 0.3 Measurement
- [x] Log every reading to a CSV file on each device: timestamp, distance, signal source, app state, battery %.
- Moved to Gate 1 when Gate 0 closed (drills E and the trace logs in [GATE1_RUNBOOK.md](GATE1_RUNBOOK.md)):
  - Run 4-hour armed sessions on at least two watch models (one older UWB model, one Series 9 or later).
  - Record **trace files** for real scenarios: phone on a table while walking away, phone snatched and carried at a run, phone in a pocket in a crowd, airplane mode switched on mid-session. These traces become the test fixtures for Phase 1.

### Gate 0
| Check | Pass |
|---|---|
| Watch keeps ranging with the app in the background or screen off | 2+ h without stopping |
| Watch battery used over 4 h armed | under 15% |
| iPhone keeps ranging when locked | 2+ h |

**Result (2026-11-24): recorded as passed on the owner's device check.** The owner reports that ranging, the heartbeat and the keep-alive work on the iPhone and the watch, and asked for Gate 0 to be closed (#54). The gate table is **not** fully measured:
- **Not recorded:** the 4-hour battery figure and the trace files. The Phase 0.3 tasks for 4-hour sessions on two watch models and for trace files stay open, and so does the trace-replay task in Phase 1.1 until fixtures exist.
- **Battery is open:** the drill in [docs/drills/2026-11-24.md](drills/2026-11-24.md) ran 152 min with the wrist down and the phone within 2 m. The watch went from 60% to 40%, which projects to about 33 points over 4 h, against the gate's under 15%. This is a straight-line projection, not a 4-hour run, so the battery check stays unverified.
- **Background ranging:** that same drill ran 152 min with no restart, which is above the 2+ h line for "Watch keeps ranging with the app in the background or screen off". The iPhone-locked check is the owner's report only.

**Closed (2026-12-03), owner's decision (#110).** Nothing above was re-measured. The two unmeasured items move into Gate 1 rather than staying open here: the 4-hour battery run (drill E) and the trace recordings (the logs from drills A–E), both in [GATE1_RUNBOOK.md](GATE1_RUNBOOK.md). The battery projection of about 33 points over 4 h still stands against the 15% line, so drill E is the check most likely to fail.

**If the battery run fails:** switch detection to Bluetooth heartbeat only (less precise distance, but signal loss still works; ADR-0018 already labels that mode), and re-plan.

---

## Phase 1 — Core detection (weeks 3–6)

**Goal:** a reliable "is my phone still with me?" signal, and an alarm on the watch.

### 1.1 Detection engine (`PTPCore`)
- [x] `DistanceSample` model: value, source (UWB or Bluetooth), timestamp.
- [x] Smoothing: moving median over about 1 s.
- [x] `PTPStateMachine` with states Disarmed, Armed, Warning, Alarm and Lost, and these transitions:
  - Armed → Warning: over the threshold for 2 s
  - Warning → Alarm: still out of range after 5 s
  - Warning → Armed: back in range
  - Armed → Alarm: no signal for 3 s
  - Alarm → Armed: owner taps "I have it"
- [x] Every timing and threshold lives in a `DetectionConfig` struct, never hard-coded.
- [ ] Unit tests that replay the Phase 0 trace files and assert the expected state at each moment.
  - Built (#112): `TraceReplayTests` replays every fixture and checks its outcome (first Warning and Alarm times against TESTING.md §2), and `scripts/cut_trace.py` makes fixtures from watch logs. Not ticked until the Gate 1 logs are in as fixtures.

### 1.2 Watch app
- [x] Armed screen: live distance, threshold bar, Disarm button.
- [x] Warning screen: amber, distance, countdown, "I have it".
- [x] Alarm screen: red, repeating haptic plus sound, "Mark as Lost", "I have it".
- [x] Link-loss watchdog that runs on the watch itself. It raises the alarm even if the phone never sends a message.
- [x] Keep the arm state and threshold on the watch, so it works without the phone.

### 1.3 iPhone app
- [x] Live Activity showing state and distance; it turns red on Alarm. It shows the watch's last reported state, which can be stale (ADR-0008); a freshness rule comes with the siren (2.2).
- [x] Sync arm state between phone and watch over WatchConnectivity (`updateApplicationContext` for state, `sendMessage` for alarm events). The watch owns the state and the phone mirrors it through the application context (ADR-0008). Still to come: `sendMessage` for alarm events with the siren (2.2), and arming from the phone with Event mode (2.1).
- [x] Local alarm event log (SQLite in `Packages/PTPStore`, ADR-0005), capped at about 30 days. It logs what the watch reports to the phone (ADR-0008), so an Alarm the phone never hears about is not in it, and times are the watch's stamp for each state (#116; receipt time for a watch build before ADR-0013).

### Gate 1
| Check | Pass |
|---|---|
| Time from separation to alert on the watch | under 5 s, median across 20 drills |
| False alarms in daily use while armed | under 1 per week, over 2 weeks of self-testing |
| Alarm when airplane mode is switched on mid-session | 10 out of 10 |

Steps and a results sheet: [GATE1_RUNBOOK.md](GATE1_RUNBOOK.md). It also carries Gate 0's 4-hour battery run and the trace recordings.

**Closed (2026-12-04), owner's decision (#148).** The owner reports drills A–C passed and daily use so far without a false alarm ([docs/drills/2026-12-04.md](drills/2026-12-04.md)). No results sheet or logs came with it, so:
- **Not measured:**
  - the median time to alert;
  - the 14 days of drill D (the runbook was one day old);
  - the trace recordings.
  Plan task 1.1 stays open until fixtures exist.
- **Battery missed:** 20% in 4 h armed against the under-15% line, and the watch was dead at about 6 h. The owner notes this watch may drain faster than usual. The cause of the 6 h depletion and a 4 h run under 15% are tracked in #149.
- **The Bluetooth-only fallback** in Gate 0 is not taken for a 5-point miss. It stays the option if #149 can't bring the drain down.

---

## Phase 2 — Arming, response and settings (weeks 7–9)

**Goal:** the app arms itself for the right occasions, and the owner can act on an alarm in one tap.

### 2.1 Arming triggers
- [ ] **Event mode:** start from watch or phone; durations of 2 h, 4 h, or until home; auto-disarm when the timer ends or the owner arrives at a safe place. Event defaults: 4 m threshold, haptics first.
  - Done (#69): start from the watch, 2 h and 4 h, auto-disarm when the timer ends, 4 m threshold. Done (#73): start from the phone, as a request the watch decides on, while the watch app is open. Built (#104): "Event until home" (capped at 12 h) from the watch or phone, and every Event ends at a safe place when the phone reports arriving there and the watch still hears it (ADR-0019). Not ticked until the owner's Gate 2 drill.
- [ ] **Visit learning:** use `CLLocationManager` visit monitoring. Store rounded place areas with visit counts in SQLite (`PTPStore`, ADR-0005); delete anything older than 60 days.
  - Built (#76): cells and arrival days in `PlaceStore`, fed by `VisitLearner` on the iPhone. Not ticked until the owner's drill shows real visits arriving.
- [ ] **New-area prompt:** on arrival somewhere visited fewer than 3 times in 60 days, the watch asks "New area. Arm PTP?". During the first 2–3 weeks, treat everywhere except home and work as unfamiliar.
  - Built (#78): an iPhone notification forwarded to the watch, whose "Arm" action arms on the watch (ADR-0011). Built (#106): for the first 14 days of learning every area counts as new, and safe places (home, work) never prompt (ADR-0011). Not ticked until the owner's drill.
- [ ] **Risky regulars and safe places:** region monitoring (iOS allows 20 regions per app); arm on arrival at a risky place, never at a safe one.
  - Built (#80): marked where you stand, watched with `CLMonitor`; a risky place asks on the watch to arm instead of arming by itself (owner's choice, ADR-0012). Not ticked until the owner's drill.
- [ ] Quick-arm complication on the watch face.
  - Built (#83): tapping "Arm PTP" opens PTP armed (checked in the Simulator). It shows a fixed icon, not the state. Not ticked until the owner's drill.

### 2.2 Response
- [ ] iPhone siren: full-screen alarm and full-volume audio while the app is alive; the owner stops it with Face ID.
  - Built (#88): on a live, fresh Alarm message from the watch (ADR-0013), checked in the Simulator. Full volume means full player volume, since apps can't raise the system volume. Not ticked until the owner's drill.
  - Also vibrates and flashes, so a phone left behind is easier to find (#85). iOS limits:
    - Audio plays in the background while the app is alive, even with the silent switch on. It can't force the volume up.
    - Vibration in the background isn't guaranteed; pulse it with the siren as best effort.
    - Torch and screen flash work only while PTP is in the foreground. The camera is unavailable in the background, and an app can't light a locked screen.
- [ ] Mark as Lost hand-off: open Find Devices on the watch, with a fallback instruction to use icloud.com/find on another device.
  - Built (#90): watchOS lets no third-party app open Find Devices, so the Lost screen shows four numbered steps to Mark As Lost, then the icloud.com/find fallback (ADR-0014). Not ticked until the owner's drill times it against the 15 s Gate 2 target.
- [ ] "I have it" stops the alarm and logs the event for tuning.
  - Built (#92): the watch queues each tap that ends a Warning or an Alarm (`transferUserInfo`) and the iPhone logs `ihaveit` (ADR-0015). Not ticked until the owner's drill shows the rows arriving.

### 2.3 Settings and onboarding
- [ ] Settings screen: alert distance, arming triggers, risky regulars, safe places, siren on/off, Event mode defaults.
  - Built (#96): alert distances (normal and Event mode, sent to the watch for its next arm), new-area and risky-place prompt toggles, and the place controls (ADR-0016). Built (#102): siren on/off, phone-only. Not ticked until the owner's drill.
- [ ] Onboarding: pair the watch, ask permissions one at a time with a reason each, ask for 1–3 risky regulars, run a test alarm.
  - Built (#98): a one-time iPhone flow; each prompt fires after its page, and the test alarm is a real walk-away alarm whose state the page shows (ADR-0017). Not ticked until the owner's drill.
- [ ] "Export diagnostics": save the alarm log as a file the user can share.
  - Built (#94): "Export alarm log" on the iPhone opens the share sheet with `ptp-alarm-log.csv`. The reading logs still go through Files. Not ticked until the owner's drill.
- [ ] Bluetooth-only mode for devices without UWB, labelled as less precise.
  - Built (#100): automatic when either device has no UWB or Nearby Interaction is refused; detection is ADR-0009's signal-strength path, labelled on both screens (ADR-0018). Not ticked until the owner's drill.

### Gate 2
| Check | Pass |
|---|---|
| Alarm to Mark as Lost screen | under 15 s in 10 drills |
| New-area prompt fires on arrival somewhere new | 9 out of 10 test visits |
| Event mode auto-disarms at home | 10 out of 10 |
| App still works if location permission is refused | Event mode and manual arming work |

Steps and a results sheet: [GATE2_RUNBOOK.md](GATE2_RUNBOOK.md). It also has the drill each Phase 2 task waits for.

---

## Phase 3 — Beta and launch (weeks 10–12)

**Goal:** real-world tuning, then App Store approval.

### 3.1 TestFlight beta
- First build: 1.0.0 (1) uploaded 2026-12-07 from `32c2ba2` (#153), processing for TestFlight. Untagged beta build; the store release follows [RELEASE.md](RELEASE.md).
- [ ] About 20 testers who commute or go out often, on a mix of watch models.
- [ ] A one-page tester guide: how to arm, how to report a false alarm, how to export diagnostics.
- [ ] Weekly review of exported logs; tune `DetectionConfig` defaults.

### 3.2 Store readiness
- [ ] Privacy nutrition labels: precise location used on-device only, not linked to identity, not collected.
- [ ] App Review notes that explain the safety use of background runtime, with a short demo video.
- [ ] App Store listing: screenshots, description, and a clear statement that the app does not lock the phone itself.
  - Draft artwork and simulator review captures are tracked in #151. Use the physical-device captures in the [listing storyboard](APP_STORE_LISTING.md) before finalising.
- [x] Pricing decision — free + optional tip jar (ADR-0020, #134).
- [x] Create the three tip products in App Store Connect (owner): app record and tips created as drafts (#146).
- [ ] Sign the Paid Apps Agreement in App Store Connect after updating the legal entity details (owner). Tips can't load in a release build until it's signed.
- [ ] Add a review screenshot of the purchase sheet to each tip and submit the tips with version 1.0 (owner).

### Gate 3
| Check | Pass |
|---|---|
| Crash-free sessions in beta | 99%+ |
| False alarms in beta | under 1 per user per week |
| App Review | approved |

---

## Later (not in v1)
- Business tier: MDM remote lock on company-managed phones (needs a server).
- Optional emergency-contact message (needs a server, and explicit consent).
- Android / Wear OS research.

## Suggested branches and issues
- One milestone per phase.
- One issue per checkbox.
- Branches: use `<type>/<issue>-<slug>` from `develop`. Open pull requests into `develop` and merge with CI green. Release through a pull request from `develop` to `main`. Follow the workflow in [AGENTS.md](../AGENTS.md).
