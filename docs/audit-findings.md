# Audit findings

Results of each `ponytail-audit` run (over-engineering only). Newest first.
Status: `applied` (fixed in that change), `open`, `wontfix` (with reason).

## 2026-12-07 · #153 release prep

Scope: `Signing.xcconfig`, project base configuration and version, `.gitignore`, release docs.

- `shrink` A `Local.xcconfig.example` file only held one line. Folded into the `Signing.xcconfig` comment. **applied**
- `Signing.xcconfig` stays: Xcode fails on a missing base configuration file, so the optional `#include?` needs a committed wrapper.

## 2026-12-07 · #151 App Store screenshot mockups

The approved artwork links from the existing listing storyboard. The mockups add no renderer, generated assets at build time, or runtime dependency. No new over-engineering findings.

## 2026-12-04 · #148 close Gate 1

Scope: docs only (drill log, the plan, HANDOVER).

Lean: nothing to cut.

## 2026-12-03 · #146 App Store Connect setup docs

Scope: docs only.

Lean: nothing to delete or simplify.

## 2026-12-03 · #144 release review: export compliance and privacy link

Scope: `PTPApp/Info.plist`, `PTPWatch/Info.plist`, `PTPApp/SettingsView.swift`, plus the pre-submission release review.

| Tag | Finding | Status |
|---|---|---|
| `native` | A plain SwiftUI `Link` opens the policy in Safari; no in-app web view needed. | `applied` |
| `delete` | Test-build reading logs and the Diagnostics workout experiment still ship (ADR-0006). | `open`: remove after Gates 1 and 2, which still use them. |

## 2026-12-03 · #142 handover refresh

Scope: `docs/HANDOVER.md`.

| Tag | Finding | Status |
|---|---|---|
| `delete` | The "Open audit items" list named items already removed in #122 and #136. | `applied`: replaced with a pointer to `audit-findings.md`. |

## 2026-12-03 · #140 StoreKit test

Scope: the `PTPAppTests` target, `TipJarTests` and the scheme's Test action.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Adding app tests to CI. | `wontfix`: the CLI cannot load `.storekit` on iOS 26 Simulators, so CI would only ever skip it. Revisit when Apple fixes FB22237318. |

## 2026-12-03 · #134 tip jar

Scope: `TipJar`, the Settings section, `Tips.storekit`, the scheme, ADR-0020 and docs.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Persisting a "has tipped" flag or tip history. | `applied`: not stored; the thank-you lasts until Settings closes. |
| `native` | A receipt check or server validation. | `applied`: StoreKit 2's `VerificationResult` only. |

## 2026-12-03 · #136 UI touch-up

Scope: the diff (`PTPApp/ContentView.swift`, `PTPWatch/StateScreens.swift`, accent colours, runbooks).

| Tag | Finding | Status |
|---|---|---|
| `native` | A colour/token file or custom fonts from the Stitch design system. | `applied`: one asset-catalog AccentColor per app plus system colours and SF fonts; no token layer. |
| `yagni` | Stitch's tab bar (Monitor/Events/Settings). | `applied`: dropped; there is no Events screen to tab to. |

## 2026-12-03 · #135 app icon

Scope: the two `AppIcon.appiconset` folders and `docs/assets/README.md`.

| Tag | Finding | Status |
|---|---|---|
| `native` | Per-size icon PNGs or a build-time render script. | `applied`: one 1024 px universal image per target; Xcode makes the sizes. The render steps live in `docs/assets/README.md`. |

## 2026-12-03 · #132 privacy manifest

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Manifests for the two extensions and the packages. | `applied`: not added; none uses a required-reason API (grep checked). |

## 2026-12-03 · #127 App Store listing

Scope: draft listing copy and screenshot storyboard.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Separate documents for store metadata and screenshot capture. | `applied`: kept the copy, storyboard and gate references in one draft. |

## 2026-12-03 · #126 App Review notes

Scope: `docs/APP_REVIEW_NOTES.md`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Separate documents for the reviewer and the owner would duplicate the device setup and alarm flow. | `applied`: one document holds a copyable review block and the shot list. |

## 2026-12-03 · #125 App Store privacy answers

Scope: docs only (`docs/APP_STORE_PRIVACY.md`).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Separate privacy summaries for reviewers and testers would repeat the existing data inventory. | `applied`: one questionnaire draft links to `docs/PRIVACY.md`. |

## 2026-12-03 · #124 tester guide

Scope: the one-page TestFlight tester guide.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Separate guides for iPhone and watch testers would duplicate setup and diagnostics steps. | `applied`: both devices are covered in one guide. |

## 2026-12-03 · #122 spike leftovers

Scope: `TokenExchange`, the `PTPCore` version enum and test, and the iPhone and watch setup subtitles.

| Tag | Finding | Status |
|---|---|---|
| `delete` | `tokenStatus` and `PTPCore.version`. | `applied` |

## 2026-12-03 · #120 store schema helper

Scope: the diff (`Database`, `AlarmLog`, `PlaceStore`, `ChosenPlaceStore`, `StoreConfig`, and docs).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A migration framework with numbered steps. | `applied`: not built; one version-1 helper, add steps with the first schema change. |

## 2026-12-03 · #118 handover refresh

Scope: docs only (`docs/HANDOVER.md`, this file's stale rows).

| Tag | Finding | Status |
|---|---|---|
| `delete` | HANDOVER's "where things stand" repeated Phase 0 detail now in the plan. | `applied`: a short state summary that points to the plan and runbooks. |

## 2026-12-03 · #116 alarm log uses the watch's time

Scope: the diff (`PTPApp/AlarmHistory.swift`, `PTPApp/PTPApp.swift`, `Shared/TokenExchange.swift`).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A new callback or a `WatchReport` parameter on `onWatchState` to carry the time. | `applied`: not built. `lastReport` is set before `watchState`, so the existing callback reads it. |

## 2026-12-03 · #114 Gate 2 runbook

Scope: docs only (`docs/GATE2_RUNBOOK.md`, HANDOVER, the plan, TESTING).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | HANDOVER and the runbook both held the Phase 2 drills. | `applied`: the per-PR notes left HANDOVER; it points to the runbook. |

## 2026-12-03 · #112 trace replay

Scope: the diff (`ReadingRow.swift`, `TraceReplayTests.swift`, `scripts/cut_trace.py`, docs).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Considered a `TraceReplay` type in `PTPCore` and a fixture manifest file. | `wontfix`: only the tests replay traces, so the replay and the expectations live in the test file. |
| `native` | Considered SwiftPM resources for the fixtures. | `wontfix`: `#filePath` finds `Tests/Fixtures` without a `Package.swift` change. |
| `shortcut` | The replay ticks without pause, so a suspended app is not modelled (`ponytail:` comment). | `open`: add it if a Gate 1 log shows a suspension that matters. |

## 2026-12-03 · #110 close Gate 0, Gate 1 runbook

Scope: docs only (`docs/GATE1_RUNBOOK.md`, the plan, HANDOVER, TESTING).

| Tag | Finding | Status |
|---|---|---|
| `reuse` | Considered a timing feature in the app for the drills. | `wontfix`: a helper's stopwatch or a video does it, and the watch logs already have the times. |

## 2026-12-03 · #108 watch link at launch

Scope: the diff (`PTPApp/PTPApp.swift`, `PTPApp/ContentView.swift`, `PTPApp/Siren.swift`, docs).

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Considered an `AppLink` holder type for the exchange, alarm history and siren. | `wontfix`: three objects built and wired in `PTPApp.init` need no type of their own. |
| review | Moving the Live Activity's watch-state update to `.onChange` could miss it while the phone is locked (#61 made it a callback for that). | `applied`: the view chains its update onto the `PTPApp` callback. |
| review | iOS may refuse to start audio in a background launch, leaving the siren screen silent when PTP is opened. | `applied`: `Siren.resume()` runs when PTP comes to the front. Whether audio starts in the background is in the #108 drill. |
| review | A launch before the first unlock may read no settings and send the default alert distances. | `applied`: the view publishes them again; unchanged values aren't resent. |
| review | In a background launch the first context can go out without the token or the Bluetooth-only flag. | `wontfix`: the view's ranging sends a full context once PTP opens; the flag is only a label and never affects alarming. |
| review | CHANGELOG stated device behaviour as fact. | `applied`: says the device drill is pending. |

## 2026-12-03 · #106 new-area learning period

Scope: the diff (`PlaceStore`, `StoreConfig`, their tests, ADR-0011 and docs).

| Tag | Finding | Status |
|---|---|---|
| `shrink` | `placeRetention` and `placeLearningPeriod` both convert a `Duration` to seconds. | `applied`: one private `seconds(_:)` helper. |
| `yagni` | Considered storing an install or "learning started" date. | `wontfix`: the earliest stored visit day already marks it, and deleting places resets it with no new data. |
| review | `isInLearningPeriod` took `MIN` over rows not yet pruned, unlike `visitCount`. | `applied`: the query keeps only rows within the retention; test added. |
| review | ADR said a gap longer than the 60-day retention restarts learning; it is 46 days (60 − 14), and UTC days make the period 13 to 14 days. | `applied`: ADR-0011 and HANDOVER corrected. |
| review | `VisitLearner.isLearning` (Always granted) and the store's learning period shared a name. | `applied`: the store's is `isInLearningPeriod`. |
| review | A home not marked safe now prompts on every arrival for two weeks, not three times. Onboarding asks only for risky places. | `open`: noted in ADR-0011 and the #106 drill; revisit if owners forget to mark home. |
| review | ADR-0011's two "Rejected" bullets sit under the notification-permission decision. | `open`: pre-existing layout, not changed here. |

## 2026-12-02 · #104 Event until home

Scope: the diff. `DetectionConfig.eventUntilHomeLimit`, `safePlaceArrivedAt` in `TokenExchange`, the safe-place branch in `PlaceWatcher`, the event end in `WatchSession`, the two "Event until home" buttons.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | A third arm mode or an "until home" flag stored next to the event. | `applied`: "until home" is an Event whose length is `eventUntilHomeLimit`; the screen label is derived from start and end. |
| `reuse` | A new "phone is with the owner" check before ending at a safe place. | `applied`: `PTPStateMachine.canEndEvent`, the same gate a timed event's end already uses (ADR-0007 decision 9). |
| `yagni` | Safe-place monitoring on the watch. | `applied`: not built. The phone already watches the places; only the arrival time crosses the link (ADR-0019). |
| `reuse` | Review: an arrival that never expires could end an Event later, away from home. | `applied`: no expiry timer. The phone already gets `CLMonitor` departures, so leaving the last safe place removes the arrival. |
| `reuse` | Codex: re-marking a safe place as risky left its identifier counted as "inside", so later arrivals were never sent. | `applied`: after a mark, the inside set keeps only stored places, using the `stored` set the monitor clean-up already builds. |
| `yagni` | Moving `TokenExchange` out of the view so a killed app's background relaunch can send the arrival. | `applied` in #108: the link is wired and started in `PTPApp`, ahead of the Gate 2 drill. |

## 2026-12-02 · #102 siren on/off

Scope: the diff. `SettingsView.sirenKey` and its toggle, the check in `Siren.receive`.

| Tag | Finding | Status |
|---|---|---|
| `reuse` | A separate "is the siren on" helper. | `applied`: the existing `SettingsView.isOn(_:)`, which already defaults a missing key to on. |
| `yagni` | Sending the setting to the watch. | `applied`: not built. Only the iPhone sounds the siren; the watch's alarm never depends on it (hard rule 5). |

## 2026-11-26 · #90 Mark as Lost hand-off

Scope: `LostView` in `PTPWatch/StateScreens.swift`.

| Tag | Finding | Status |
|---|---|---|
| `delete` | Trying undocumented Find My URL schemes before showing the steps. | `applied`: not built. Unsupported, can break silently, against the spirit of hard rule 2 (ADR-0014). |
| `yagni` | A debug argument to open the Lost screen for evidence. | `applied`: not added. The existing `latchedState` restore takes a launch argument (`-latchedState lost`). |

## 2026-11-26 · #94 export alarm log

Scope: `AlarmLog.csv` in `PTPStore`, `AlarmLogExport` in `PTPApp/AlarmHistory.swift`, the share button.

| Tag | Finding | Status |
|---|---|---|
| `native` | Writing a temporary file and handing its URL to a share sheet. | `applied`: a `Transferable` with `.suggestedFileName`; `ShareLink` makes the file, and nothing lingers in tmp. |
| `shrink` | Reading the log into the view on every render to build the share item. | `applied`: the export reads the log only when the owner shares. |
| `yagni` | Bundling the reading logs into the same export. | `applied`: not built. They're in Files already; add when "Export diagnostics" needs one file. |

## 2026-11-26 · #96 settings screen

Scope: `SettingsView`, `DetectionConfig.withOwnerDistances`, the distance sync in `TokenExchange`, `WatchSession.arm`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A settings model object and a settings store type. | `applied`: `@AppStorage` on the phone, two `UserDefaults` keys on the watch. |
| `native` | App-group storage for settings (ADR-0002). | `applied`: the app's own `UserDefaults`; no extension reads them (ADR-0016). |
| `shrink` | A wrapper type to pass the received context to the main actor. | `applied`: reverted. Two more values are extracted the way the others are; it also keeps the diff off #89's lines. |
| `yagni` | Applying a new distance mid-session. | `applied`: not built. The watch reads the distances at arm, so the machine never changes threshold under a running verdict. |

## 2026-11-26 · #98 onboarding

Scope: `PTPApp/OnboardingView.swift`, the onboarding hooks in `PTPApp/ContentView.swift`, and the pairing flags in `Shared/TokenExchange.swift`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | First draft moved the whole launch `.task` into a new wrapper view to switch between onboarding and the main screen. | `applied`: a `fullScreenCover` on the existing view; the launch code stays put, two starts gained an `if`. |
| `shrink` | `PlaceWatcher` created its `CLMonitor` at launch, which made iOS ask for location before onboarding's page. | `applied`: the existing startup moved into `startMonitor()`, run at launch once location is answered or at the first mark. |
| `reuse` | Risky-place marking during onboarding. | `applied`: calls `PlaceWatcher.mark(.risky)`; no second marking path. |
| `yagni` | Considered saving the current page so a relaunch mid-onboarding resumes. | `wontfix`: eight short pages; starting over costs seconds, and iOS remembers answered prompts. |
| `yagni` | Considered a simulated test alarm triggered from the phone. | `wontfix`: a real walk-away alarm tests the whole path and needs no new message (ADR-0017). |

## 2026-11-26 · #92 log "I have it"

Scope: `iHaveIt()` in `PTPWatch/WatchSession.swift`, `logIHaveIt` and `didReceiveUserInfo` in `Shared/TokenExchange.swift`, `AlarmHistory`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A log-event type with a kind field, for words beyond `ihaveit`. | `applied`: not built. One key holding the time; add a kind when a second event needs the channel. |
| `native` | Sending the tap in the application context or with `sendMessage`. | `applied`: `transferUserInfo`, the system's queue, delivers every tap in order without retry code. |
| `shrink` | `AlarmHistory` wrote to the log in two places. | `applied`: one private `record(_:at:)`. |

## 2026-12-01 · #100 Bluetooth-only mode

Scope: `Shared/Ranging.swift`, `Shared/TokenExchange.swift`, the labels in `PTPApp/ContentView.swift` and `PTPWatch/StateScreens.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Considered a separate Bluetooth-only detection path with its own thresholds. | `wontfix`: ADR-0009's signal-strength rule already decides when there is no distance; this change only detects and labels it. |
| `yagni` | Considered an owner toggle to force Bluetooth-only. | `wontfix` until Gate 0's battery check fails (ADR-0018). |
| `shrink` | The context flag is sent only when true. | `applied`: an absent key reads as false, so phones with UWB send nothing new. |
## 2026-11-26 · #88 iPhone siren

Scope: whole repo, mainly `PTPApp/Siren.swift`, `PTPCore/WatchReport.swift` and the stamped state in `Shared/TokenExchange.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A persistent sequence counter for watch states, as ADR-0008 suggested. | `applied`: not built. The paired devices share the clock, so the send time orders states and survives relaunches (ADR-0013). |
| `native` | A bundled siren audio file. | `applied`: not added. A 30-line `AVAudioSourceNode` square wave; no asset, no pbxproj resource. |
| `yagni` | A notification or Critical Alert fallback when the app is in the background. | `applied`: not built. Waits on the #88 drill showing what iOS allows a woken app to do. |
| `yagni` | A separate `SirenService` file for the full-screen view. | `applied`: `SirenView` lives next to its one caller in `ContentView.swift`. |

## 2026-11-25 · #82 shared store-file setup

Scope: `openStore` in `PTPApp/AlarmHistory.swift` and its three callers (`AlarmHistory`, `VisitLearner`, `PlaceWatcher`).

| Tag | Finding | Status |
|---|---|---|
| `shrink` | Three copies of the folder, file protection and backup-exclusion setup. | `applied`: one generic `openStore(_:_:)`, 27 lines to 15. |
| `yagni` | A new file or a store protocol for the helper. | `applied`: not added. A free function next to its first caller; no pbxproj change. |

## 2026-11-25 · #83 quick-arm complication

Scope: whole repo, mainly `PTPWatchWidget/QuickArmWidget.swift` and the `onOpenURL` handler in `PTPWatch/PTPWatchApp.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | An App Group so the complication shows the live state (Armed, Alarm). | `applied`: not built. The complication is a button; add the group when the face should show the state. |
| `yagni` | A `ptp` URL scheme in the watch Info.plist. | `applied`: not added. Tested in the Simulator: the complication's link reaches the app without it. |
| `native` | A separate arm path for the complication. | `applied`: reuses `restore()` then `arm(.normal)`, the same two calls as the new-area "Arm" action. |

## 2026-11-25 · #85 siren vibration and flash

Scope: the diff. Docs only: four lines under the 2.2 siren task in `IMPLEMENTATION_PLAN.md`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A separate plan task for flash and vibration. | `applied`: kept as a sub-bullet of the siren task; they share its trigger and its Face ID stop. |

## 2026-11-25 · #80 risky and safe places

Scope: whole repo, mainly `PTPApp/PlaceWatcher.swift` and `PTPStore/ChosenPlaceStore.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A map picker, place names and a per-place list. | `applied`: not built. "Mark here" is the owner's choice; editing waits for Settings (2.3). |
| `yagni` | A second notification category for risky places. | `applied`: reuses `NEW_AREA`, whose "Arm" action already arms on the watch. |
| `shrink` | `PlaceWatcher` repeats the file protection and backup setup a third time (`AlarmHistory`, `VisitLearner`). | `applied` in #82: one `openStore` helper. |
| `shrink` | `place(containingLatitude:longitude:)` scans every row with a flat-earth distance. | `applied`: at most 20 rows and a 150 m radius; marked with a `ponytail:` comment. |

## 2026-11-25 · #78 new-area prompt

Scope: whole repo, mainly `PTPApp/VisitLearner.swift`, `PTPWatch/NewAreaPrompt.swift` and `PlaceStore.isNewArea`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A phone-to-watch message, queue or reply for the prompt. | `applied`: not built. iOS forwards the phone's notification; the watch answers it locally. |
| `yagni` | A phone handler for "Arm" that would ask the watch to arm. | `applied`: not built. The phone registers the action only so the forwarded notification shows it; on the phone it just opens PTP (ADR-0008). |
| `yagni` | A settings switch for the prompt. | `applied`: not built. Refusing notifications turns it off; settings come in 2.3. |
| `shrink` | `"NEW_AREA"` is spelled in two files (phone and watch). | `open`: a shared constant in `Shared/` if a third use appears. |

## 2026-11-24 · #76 visit learning

Scope: whole repo, mainly `Packages/PTPStore/Sources/PTPStore/PlaceStore.swift` and `PTPApp/VisitLearner.swift`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | `PlaceStore` repeats `AlarmLog`'s schema-version switch and retention arithmetic, and `VisitLearner` repeats `AlarmHistory`'s file protection and backup exclusion (about 25 lines each). | `applied (#120)`: all three stores use `Database.migrate(toVersion1:)`. `AlarmLog` and `PlaceStore` share the retention duration conversion. `openStore` already shared file protection and backup exclusion. |
| `yagni` | `PlaceStore.visitCount(area:now:)` has no caller yet. | `applied (#78)`: the new-area prompt calls `PlaceStore.isNewArea`, which uses `visitCount`. |
| `shrink` | `VisitLearner.init(now:)` took a date nobody passed. | `applied`: plain `init()`. |
| `yagni` | A row per cell with a running count and a last-visit time, beside the per-visit rows. | `applied`: not built. A `COUNT(*)` over per-day rows answers the question. |

## 2026-11-24 · #73 start an event from the iPhone

Scope: whole repo, mainly `Shared/TokenExchange.swift` and `PTPApp/ContentView.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A queued request with an expiry time and a request ID, for when the watch app is closed. | `applied`: not built. The request is sent only while the watch is reachable. |
| `yagni` | A reply from the watch saying whether it armed. | `applied`: not built. The mirrored state already tells the phone. |
| `yagni` | A command enum for future phone-to-watch requests. | `applied`: one key with a number of seconds. |

## 2026-11-24 · #69 Event mode timer on the watch

Scope: whole repo, mainly `PTPWatch/WatchSession.swift` and `PTPWatch/StateScreens.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A custom duration picker. | `applied`: two buttons from `DetectionConfig.eventDurations`. |
| `yagni` | A separate timer task or a scheduled background refresh for the end of the event. | `applied`: the existing tick loop checks the end time. |
| `yagni` | Putting the event's end inside the state machine's clock. | `applied`: a wall-clock time beside the arm mode, so it survives a restart; the machine keeps one job. |

## 2026-11-24 · #67 signal strength without UWB

Scope: whole repo, mainly `PTPStateMachine.swift` and `PTPWatch/HeartbeatReceiver.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A path-loss model that turns signal strength into metres. | `applied`: not built. Three bands (far, between, near) are all the signal supports. |
| `shrink` | A second smoother type for signal strength. | `applied`: `MedianSmoother` is reused; it holds dBm in its number field. |
| `yagni` | Per-device calibration screens and stored thresholds. | `applied`: not built. Two `DetectionConfig` numbers, set from the #67 logs. |
| `delete` | `demoRSSI`, a debug-only launch argument that feeds a signal strength for Simulator screenshots. | `open`: delete with `demoDistance` once fixtures can drive the UI. |

## 2026-11-24 · #65 alarm log written by the app

Scope: whole repo, mainly `PTPApp/AlarmHistory.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | A screen listing past alarms. | `applied`: not built. One count line; the list comes with settings and export (2.3). |
| `yagni` | A separate database-location service with an app-group container. | `applied`: one file in Application Support. Move it only if the widget ever reads it. |
| `shrink` | Entries are stamped when the phone hears of a change, and two Alarms the phone never saw apart are logged as one. | `partly fixed (#116)`: rows carry the watch's stamp. Two Alarms the phone never saw apart still log as one and need a sequence number. |
| `shrink` | `AlarmHistory` counts by reading every event after each write. | `open`: fine for a 30-day log; add a `COUNT(*)` query if it ever shows up in a profile. |

## 2026-11-24 · #63 PTPStore alarm log

Scope: whole repo, mainly `Packages/PTPStore`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | ADR-0005 lists a transaction helper in the wrapper. | `applied`: not built. No store writes two statements that must land together yet; add it with `PlaceStore`. |
| `yagni` | A migration framework with numbered steps. | `applied`: one `PRAGMA user_version` check. Add steps when a second schema version exists. |
| `yagni` | A typed enum for event kinds and a Codable row type. | `applied`: the kind is one word of text. Type it when the app writes events. |
| `shrink` | `Database.run` returns every column as text or a number, nothing else. | `open`: fine for two columns; extend when a store needs integers or blobs. |

## 2026-11-24 · #61 Live Activity state

Scope: whole repo, mainly `PTPLiveActivity/PTPLiveActivityBundle.swift` and `PTPApp/LiveActivityController.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Linking `PTPCore` into the widget extension to pass a typed state. | `applied`: not done. The activity carries the raw string. |
| `yagni` | A stale date and an "out of date" look for an old Alarm. | `open`: needs a freshness rule (ADR-0008); decide with the siren (2.2). |
| `delete` | `demoWatchState`, a debug-only launch argument that feeds a watch state for Simulator screenshots. | `open`: delete with `demoDistance` once fixtures or a paired Simulator can drive the UI. |

## 2026-11-24 · #59 watch state mirrored on the iPhone

Scope: whole repo, mainly `Shared/TokenExchange.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Arm and Disarm buttons on the phone, sent to the watch as requests. | `applied`: not built. Comes with Event mode (2.1). |
| `yagni` | A separate sync service and a Codable snapshot type. | `applied`: one string key in the application context `TokenExchange` already publishes. |
| `stdlib` | Hand-written strings for the stored arm mode and latched state. | `applied`: `String` raw values on `PTPState` and `ArmMode`. |
| `shrink` | `TokenExchange` now carries tokens, the heartbeat ID, logs and state; the architecture doc calls it `PairingService`. | `wontfix`: ARCHITECTURE.md names `TokenExchange` as today's `PairingService`. A rename is churn with no reader gain. |

## 2026-11-24 · #57 ranging restart loop

Scope: whole repo, mainly `Shared/Ranging.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Exponential backoff with a retry cap for restarting ranging. | `applied`: not built. One fixed delay from `DetectionConfig`; add backoff only if a device log shows the 2 s retry still costs too much. |
| `shrink` | Ranging still retries every 2 s for as long as the watch app is in the background, where it can't range. | `open`: pause the retry until the app is active again, once a device log shows which error repeats. |

## 2026-11-24 · #51 watch session after suspension and relaunch

Scope: whole repo, mainly `PTPWatch/WatchSession.swift`, `PTPWatch/KeepAlive.swift` and `PTPStateMachine.swift`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | A stored flag for "not protected", kept in step with the keep-alive by hand. | `applied`: a computed property over `KeepAlive.mode`. |
| `yagni` | Retry timers or backoff for restarting the keep-alive. | `applied`: not built. One restart when a running session ends, one more each time the app becomes active. |
| `yagni` | A general "restore any state" initialiser on the state machine. | `applied`: `restoreLatched` takes Alarm or Lost only. |
| `shrink` | Suspension is detected from the gap between calls, in the app target, where it can't be unit-tested. | `open`: replace with a lifecycle signal if the #51 device drill shows late ticks. |

## 2026-11-24 · #50 watch screens

Scope: whole repo, mainly `PTPWatch/StateScreens.swift`, `PTPWatch/WatchSession.swift` and `PTPWatch/ContentView.swift`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | The issue planned one file per screen in `PTPWatch/Screens/`. | `applied`: five small views in one file, `StateScreens.swift`. Split when a screen grows. |
| `native` | A custom threshold bar. | `applied`: `ProgressView(value:)`. |
| `yagni` | A custom alarm tone with its own audio session. | `applied`: not built. System haptics only; a louder tone belongs with the phone siren (2.2). |
| `shrink` | The setup screen carried manual keep-alive buttons next to Arm (open from #49). | `applied`: moved to Diagnostics, reachable only while Disarmed. Delete with the reading log after Gate 0. |
| `delete` | `demoDistance`, a debug-only launch argument that feeds a fixed distance for Simulator screenshots. | `open`: delete once trace fixtures can drive the UI. |

## 2026-11-24 · #49 watch session and watchdog

Scope: whole repo, mainly `PTPWatch/WatchSession.swift` and `PTPWatch/ContentView.swift`.

| Tag | Finding | Status |
|---|---|---|
| `delete` | The architecture named a separate `Watchdog` type. | `applied`: not built. The watchdog is `WatchSession` ticking `PTPStateMachine`; its signal-loss rule already does the job. |
| `yagni` | A keep-alive mode setting (runtime or workout). | `applied`: one call to `startRuntime()`. Change the line when Gate 0 picks the mode. |
| `yagni` | A stored, user-set threshold on the watch. | `applied`: only the arm mode is stored; distances come from `DetectionConfig`. Add a stored value with Settings (2.3). |
| `yagni` | A separate "waiting for link" state after arming. | `applied`: one flag in `PTPStateMachine` and one delay in `DetectionConfig` (ADR-0007 decision 5). |
| `shrink` | The setup screen still carries the manual keep-alive buttons next to Arm, and they can stop the keep-alive while armed. | `applied (#50)`: behind Diagnostics. They leave with the reading log. |

## 2026-11-24 · #47 state machine

Scope: whole repo, mainly `PTPCore/PTPStateMachine.swift` and `DetectionConfig`.

| Tag | Finding | Status |
|---|---|---|
| `delete` | The architecture names a `DetectionEngine` type between the smoother and the state machine. | `applied`: not built. The state machine owns the smoother; ARCHITECTURE.md says so. |
| `yagni` | No hysteresis around the alert distance. | `open`: add it only if real traces show Armed and Warning flapping (ADR-0007). |
| `yagni` | `ArmMode` has two cases chosen by the caller, not a free threshold. | `applied`: the two distances stay in `DetectionConfig`. A user-set alert distance (Phase 2.3 settings) will need a third route. |
| `shrink` | `PTPStateMachine` isn't wired into `Ranging` or any screen. | `applied (#49)`: the watch screen feeds ranging and heartbeat samples through `WatchSession` to `PTPStateMachine`. |

## 2026-11-24 · #45 moving-median smoothing

Scope: whole repo, mainly `PTPCore/MedianSmoother.swift` and `DetectionConfig`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | The smoother sorts its window on every sample. | `wontfix`: the window holds about ten readings at UWB rates. Marked with a `ponytail:` comment; switch to an ordered insert only if profiling on the watch says so. |
| `yagni` | `MedianSmoother` has no user yet. | `applied (#47)`: `PTPStateMachine` uses the smoother for distance readings. |
| `yagni` | A reading that arrives out of time order is judged against the newest time seen. | `applied`: one `max`, no reordering buffer. |

## 2026-11-23 · #43 DistanceSample

Scope: whole repo, mainly `PTPCore/DistanceSample.swift`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | `DistanceSample` has no user yet. | `applied (#45)`: `MedianSmoother.add` takes a `DistanceSample`. |
| `shrink` | `ReadingRow` and `DistanceSample` both carry a distance, a source and a time. | `open`: when `ReadingLog` is folded into "Export diagnostics", build the row from a sample instead of separate fields. |
| `delete` | A separate source enum for samples. | `applied`: reused `ReadingSource` and moved it next to `DistanceSample`. |

## 2026-11-23 · #41 Gate 0 runbook

Scope: whole repo. Docs only.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | The log is read with two `awk` commands in the runbook, not a script or a Swift tool. | `applied`: Gate 0 is run a handful of times. Write a tool only if Phase 3's weekly log reviews need one. |
| `delete` | HANDOVER.md keeps a short list of the device checks next to the runbook. | `applied (#118)`: HANDOVER links to the runbooks and keeps the checks they do not cover. |

## 2026-11-23 · #39 CSV reading log

Scope: whole repo, mainly `Shared/ReadingLog.swift`, `PTPCore/ReadingRow.swift` and the watch-to-phone file transfer in `TokenExchange`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | The reading log, its "Log: N rows" lines, the "Send logs to phone" button and the two Files-app keys in `PTPApp/Info.plist` exist only to measure Gate 0 and record traces. | `open`: delete them (or fold them into Phase 2's "Export diagnostics") before the beta. PRIVACY.md says the log goes before public release. |
| `shrink` | The phone's `didReceive file` handler replaced a file with `replaceItemAt` and failed the whole save if setting attributes failed. | `applied`: remove, move, then best-effort backup exclusion. |
| `shrink` | Log files are never deleted, and every launch starts a new one. | `open`: fine for the spike (a 4-hour session is a few MB). The owner deletes them in Files. |
| `yagni` | `ReadingLog` is a singleton and writes on the main actor on every reading. | `wontfix`: one log per app is the truth, and a write per reading keeps rows if the app is killed. Revisit only if device logs show dropped readings. |

## 2026-11-23 · #37 Bluetooth heartbeat

Scope: whole repo, mainly `HeartbeatSender`, `HeartbeatReceiver`, `Shared/Heartbeat.swift` and the new `DetectionConfig`.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | `DetectionConfig` holds only `heartbeatInterval` for now. | `applied`: the smallest version that keeps hard rule 4. Phase 1.1 adds the thresholds to the same struct. |
| `shrink` | A beat is skipped when the transmit queue is full (`updateValue` returns false), with no `peripheralManagerIsReady` retry. | `open`: fine for the spike. Add the retry if device logs show missed beats. |

## 2026-11-23 · #35 watch keep-alive spike

Scope: whole repo, mainly `PTPWatch/KeepAlive.swift` (about 190 lines) and the watch's `Info.plist` and entitlements.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Both keep-alive modes and their buttons exist only to measure Gate 0. | `open`: once the Gate 0 numbers are in, keep the winning mode (plus an ADR if it's the workout route), and delete the other mode and the spike buttons. |

## 2026-11-23 · #32 handover document

Scope: whole repo. Docs only.

| Tag | Finding | Status |
|---|---|---|
| `delete` | The XcodeGen spec was kept outside the repo (#10), so a new agent couldn't regenerate the project. | `applied`: a copy is in `docs/HANDOVER.md`. `PTP.xcodeproj` stays the source of truth. |

## 2026-11-23 · #30 SQLite instead of SwiftData

Scope: whole repo. Docs only: ADR-0005 plus one-line updates in the plan, architecture, privacy and ADR index.

| Tag | Finding | Status |
|---|---|---|
| `native` | ADR-0005 uses the system `SQLite3` library rather than a third-party wrapper (for example GRDB). | `applied`: no new dependency. The thin wrapper gets written in Phase 1.3, when the first store needs it. |

## 2026-11-23 · #29 Live Activity

Scope: whole repo, mainly `ActivityShared/`, `PTPApp/LiveActivityController.swift`, the widget bundle and `Ranging.setReading`.

| Tag | Finding | Status |
|---|---|---|
| `delete` | Placeholder widget (open since #10). | `applied`: the real `ActivityConfiguration` replaces it. |
| `shrink` | `Ranging` set `state` and `distanceMeters` in eight places. | `applied` (Codex): one `setReading` funnel, which also drives `onChange` for the Live Activity. |

## 2026-11-23 · #27 live distance (NISession)

Scope: whole repo, mainly the new `Shared/Ranging.swift` (about 110 lines) and the `TokenExchange` refactor.

| Tag | Finding | Status |
|---|---|---|
| `delete` | `TokenExchange` owned an `NISession` only to get a token. | `applied`: `Ranging` now owns the session, and `TokenExchange` is WatchConnectivity only (`publish(_:)`, `onPeerToken`). That's one owner per framework. |
| `yagni` | `tokenStatus` is still computed but no longer shown on screen. | `applied (#122)`: deleted. |

## 2026-11-23 · #25 discovery-token exchange

Scope: whole repo, mainly `Shared/TokenExchange.swift` (about 120 lines) and two `ContentView` lines.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | The link and token status lines on both screens are spike diagnostics, not product UI. | `open`: replace them with the Phase 1 armed screens (task 1.2), and keep the status only where the owner needs it. |

Lean otherwise. The shared folder is the smallest way to give both app targets one WatchConnectivity and Nearby Interaction glue file without breaking `PTPCore` purity.
## 2026-11-23 · #23 CI workflow

Scope: whole repo, mainly `.github/workflows/ci.yml` (one job, 6 steps).

| Tag | Finding | Status |
|---|---|---|
| `shrink` | A push to a branch with an open PR ran CI twice, once for `push` and once for `pull_request`, because their refs fall in different concurrency groups. | `applied`: twice the doubled demand left the `pull_request` job without a macOS arm64 runner (GitHub capacity notice). `push` is now limited to `develop`/`main`. Every change still gets CI through its PR, and every merge through its `develop` push. |

## 2026-11-23 · #21 minimum versions

Scope: whole repo. Change is one checkbox: the versions were already set by #10 and #15.

No findings. Lean already.

## 2026-11-23 · #19 capabilities and Info.plist keys

Scope: whole repo. Change is a 1-key `PTPApp/Info.plist` and build-setting keys for the two app targets.

| Tag | Finding | Status |
|---|---|---|
| `native` | `PTPApp/Info.plist` exists only for `UIBackgroundModes`. Xcode's `INFOPLIST_KEY_*` settings can't hold an array. | `applied`: kept the file to that single key, and every other key stays a generated build setting. |
| `yagni` | The `location` background mode is declared before any location code exists (it arrives in Phase 2). | `applied (#76, #80)`: used by `VisitLearner` and `PlaceWatcher`. |

## 2026-11-23 · #17 App Group

Scope: whole repo. Change is two `.entitlements` files, two `CODE_SIGN_ENTITLEMENTS` settings and one README line.

No findings. Lean already. (The group ID appears in both `.entitlements` files and the README, with no shared constant; none is needed until code reads the container in task 0.2.)

## 2026-11-23 · #15 PTPCore package

Scope: whole repo, mainly `Packages/PTPCore` and the two `ContentView` files.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | `PTPCore.version` exists only to prove the package links and runs in both apps. | `applied (#122)`: deleted with its test and the subtitle text. |

## 2026-11-23 · #11 branch-flow docs

Scope: whole repo. Change is two lines in `phase-status/SKILL.md` and `IMPLEMENTATION_PLAN.md`.

No findings. Lean already.

## 2026-11-23 · #2 guard_bash force-push false positive

Scope: whole repo, mainly `.claude/hooks/guard_bash.py`.

| Tag | Finding | Status |
|---|---|---|
| `shrink` | After the Codex cloud review (round 3), the hook grew from 34 to 120 lines. Most of it is `shell_source()`, a small heredoc and comment stripper that runs before `shlex`. | `wontfix`: a regex that only checks the start of a command missed every shell prefix (`command`, `sudo`, `then`, ...), and stdlib `shlex` can't skip heredoc bodies. 51 cases in `test_guard_bash.py` cover it, and a `ponytail:` comment names what remains (`eval`, aliases, variables). |

## 2026-11-23 · #10 Xcode project

Scope: whole repo, mainly the new `PTP.xcodeproj` and three placeholder targets.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | The widget's `PlaceholderProvider`, entry and static widget exist only so the extension builds. | `applied` in #29: replaced by the `ActivityConfiguration`, and the placeholder is deleted. |
| `delete` | XcodeGen spec. | `applied`: generated the project once and kept the spec out of the repo, so there's one source of truth (`PTP.xcodeproj`). |

## 2026-11-23 · #8 model roles

Scope: whole repo. Docs only: `docs/MODEL_ROLES.md` and summaries in AGENTS.md and CLAUDE.md.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | Considered adding `.claude/agents/implementer.md` and `reviewer.md` subagent files. | `wontfix` for now: the Agent tool's `model` parameter and `opusplan` already cover the roles. Add the files if the same prompts get retyped often. |

## 2026-11-23 · #6 ignore graphify-out

Scope: whole repo. Change is one `.gitignore` rule.

No findings. Lean already.

## 2026-11-23 · #4 apple-skills plugin

Scope: whole repo. Change is 11 lines of settings plus a CLAUDE.md section.

| Tag | Finding | Status |
|---|---|---|
| `native` | Considered copying the skills into `.claude/skills/`. | `applied`: used the plugin's own marketplace through `extraKnownMarketplaces` instead. That keeps 400+ third-party files out of the repo and lets it update upstream. |

Lean otherwise.

## 2026-11-23 · #1 workflow rules and git hooks

Scope: whole repo (docs, `.claude/hooks/`, `.githooks/`). No Swift code yet.

| Tag | Finding | Status |
|---|---|---|
| `yagni` | `guard_bash.py` and `.githooks/pre-push` both block pushes to `main`/`develop`. | `wontfix`: the git hook only runs where `core.hooksPath` is set; the Claude hook covers agent sessions in checkouts without it. |

Lean otherwise. Correctness bugs are out of this audit's scope and go to their own issue
(guard_bash ` +x` false positive: #2).
