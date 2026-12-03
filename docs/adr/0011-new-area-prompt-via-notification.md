# ADR-0011: The new-area prompt is an iPhone notification the watch answers

- **Status:** Proposed
- **Date:** 2026-11-25

## Context
ADR-0003 says the watch asks "New area. Arm PTP?" on arrival somewhere visited fewer than 3 times in 60 days. Visits are learned on the iPhone (ADR-0010), usually while the phone is in a pocket and the PTP apps on both devices are in the background. The watch owns the arm state (ADR-0008), so the phone must never arm it, and a WatchConnectivity message only reaches the watch app while it is running (#73).

## Decision
1. **The iPhone posts a local notification** ("New area", "Arm PTP on your watch?", category `NEW_AREA`) when an arrival report comes for an area with fewer than `StoreConfig.newAreaMinVisits` (3) visit days in the last 60 days, counted before this visit is recorded. Departure and late reports never prompt. The notification carries no coordinate, area key or place name.
2. **iOS forwards it to the watch** while the phone is locked and the watch is worn. Both apps register the category with an "Arm" action that opens the app, because the actions shown on a forwarded notification come from the iPhone's registration. Chosen on the watch, the watch app handles it and arms in normal mode on the watch itself. Chosen on the phone, it only opens PTP: the phone has no handler that arms, so the phone still can't arm the watch.
3. **The first two weeks prompt everywhere but the owner's places** (#106). Until `StoreConfig.placeLearningPeriod` (14 days) has passed since the earliest visit day within the 60-day retention, every area counts as new, whatever its visit count, because a few days of visits say little. Days are UTC days, so the period ends 13 to 14 days after the first real visit. An empty store is in the period, so "Delete learned places" starts it again. So does a gap of more than 46 days (60 − 14) with no visit: once the visits before the gap expire, the earliest left is less than 14 days old, and every place prompts again until that one is. Home and work are the owner's safe places, which already silence the prompt (ADR-0012). The plan asks for 2–3 weeks; 14 days is the low end, to keep a home or work not yet marked safe from prompting for longer.
4. **Notification permission is asked when place learning starts** (right after Always location is granted, or at launch for an owner who granted it earlier), so the reason is clear. Refusing it still learns visits; there is just no prompt.
   - Rejected: `sendMessage` or `transferUserInfo` to the watch app. The first needs the watch app running; the second arrives late and still needs the app to show something.
   - Rejected: a threshold in `DetectionConfig`. It is a visit count about stored places, not a detection timing or distance, so it sits beside the 60-day retention in `StoreConfig`.

## Consequences
- **No prompt on the watch while the phone is unlocked and in use**: iOS shows the notification on the phone then, and its "Arm" only opens PTP on the phone. The owner can still arm from the watch.
- The prompt comes when iOS reports the arrival, which can be minutes after arriving.
- **Home and work are special only once marked safe.** A home or work not marked safe prompts on every arrival in the first two weeks (decision 3), then until it has 3 visit days, like any other place. Onboarding asks only for risky places; safe places are marked from the main screen or Settings. Revisit if owners forget to mark home.
- Whether the watch shows the forwarded notification with "Arm" and arms from it must be checked on devices.
