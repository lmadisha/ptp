# Changelog

All notable changes are recorded here. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions: [Semantic Versioning](https://semver.org/).

## [Unreleased]
### Added
- Release setup: version 1.0.0 for all targets, an optional git-ignored `Local.xcconfig` for the signing team (through `Signing.xcconfig`), and a release runbook (`docs/RELEASE.md`, #153).
- Privacy manifests for the iPhone and Apple Watch apps (#132).
- Project docs: README, implementation plan, architecture, ADRs 0001–0004, privacy, testing, contributing.
- Open-source setup: MIT license, security policy, code of conduct, issue and pull-request templates.
- AI agent setup: AGENTS.md, CLAUDE.md, Claude Code skills and hooks.
- Issue, branch and PR workflow (`develop` → `main`), PR evidence rules, and `.githooks/` that block commits and pushes to `main` and `develop` (#1).
- `apple-skills` Claude Code plugin enabled for the project, with the skills that break the hard rules listed in CLAUDE.md (#4).
- Model roles: Claude Opus/Fable or GPT-6.2 Astra plan and review, Claude Sonnet or GPT-6.2 Sol implement, Haiku or Luna run QA (`docs/MODEL_ROLES.md`, #8).
- Xcode project `PTP.xcodeproj` with placeholder `PTPApp` (iOS 18.4), `PTPWatch` (watchOS 11) and `PTPLiveActivity` targets (#10).
- Local Swift package `Packages/PTPCore` (iOS 18.4, watchOS 11, macOS 15) with Swift Testing, linked into `PTPApp` and `PTPWatch` (#15).
- App Group `group.com.lmadisha.ptp` shared by `PTPApp` and `PTPLiveActivity` (#17).
- Nearby Interaction usage description (iPhone and watch), `audio` and `location` background modes, and Live Activities support in `PTPApp` (#19).
- CI (`.github/workflows/ci.yml`): `PTPCore` tests, both app builds for the Simulator, and hook tests on every PR and on pushes to `develop`/`main` (#23).
- Spike: phone and watch exchange Nearby Interaction discovery tokens over WatchConnectivity (`Shared/TokenExchange.swift`), with status on both screens (#25).
- Spike: an `NISession` on both devices ranges against the peer token and shows the live distance in metres (`Shared/Ranging.swift`). Nearby Interaction moved out of `TokenExchange` (#27).
- Spike: a Live Activity (Lock Screen and Dynamic Island) shows the ranging state and distance, so iPhone ranging can continue in the background (ADR-0004). It replaces the placeholder widget (#29).
- Spike: the watch can try two keep-alive modes, an extended runtime session (`physical-therapy`) or an `HKWorkoutSession` that saves nothing to Health, to measure how long it stays armed (#35).
- Spike: a Bluetooth heartbeat from the iPhone (peripheral) to the watch (central), once per `DetectionConfig.heartbeatInterval`, with the last beat shown on the watch. First `DetectionConfig` in `PTPCore` (#37).
- Spike: both apps log every reading (time, distance, signal source, app state, battery %) to a CSV file in their Documents folder. The iPhone's folder shows in the Files app, and the watch can send its files to the phone (ADR-0006). `ReadingRow` in `PTPCore` formats the rows (#39).
- Gate 0 runbook (`docs/GATE0_RUNBOOK.md`): exact device steps for the short checks, the 4-hour sessions and the trace recordings, with commands that read a log (#41).
- `DistanceSample` in `PTPCore`: an optional distance in metres, the source (UWB or Bluetooth) and the time since the session started. First Phase 1 type; nothing uses it yet (#43).
- `MedianSmoother` in `PTPCore`: the median distance over `DetectionConfig.smoothingWindow` (1 s), so one wild reading can't cross a threshold. Nothing uses it yet (#45).
- `PTPStateMachine` in `PTPCore`: Disarmed, Armed, Warning, Alarm and Lost, driven by samples, ticks and owner actions. Alert distances (8 m, Event mode 4 m) and delays (2 s, 5 s, 3 s) are in `DetectionConfig`. ADR-0007 records the signal-loss rules. Not wired into the apps yet (#47).
- `WatchSession` on the watch: it keeps the arm mode, feeds UWB and heartbeat samples to `PTPStateMachine` on the watch's own clock and ticks it, so the watch alarms on signal loss without any message from the phone. The tick period is `DetectionConfig.tickInterval` (0.5 s). The setup screen gains Arm, Disarm, "I have it" and "Mark as Lost" buttons. Arming allows 10 s of silence until the first sample (`DetectionConfig.linkStartupDelay`, ADR-0007 decision 5) (#49).
- The watch shows separate Disarmed, Armed, Warning, Alarm and Lost screens. Armed shows live distance and the alert threshold, Warning adds a countdown, and Alarm repeats the notification haptic. "I have it" returns to Armed from Warning or Alarm. Setup readings and controls are under Diagnostics (#50).
- `Packages/PTPStore`: a SQLite alarm event log through the system `SQLite3` library, with 30-day retention. Not linked into the app yet (ADR-0005, now Accepted; #63).
- The iPhone app writes the alarm log: one entry when the watch reports an Alarm and one when it ends. The database is file-protected and excluded from backup (#65).
- The watch reads the heartbeat's signal strength, logs it, and uses it to judge range when it has no UWB distance, for example with PTP off screen. Thresholds are provisional until tuned from device logs (ADR-0009, #67).
- Event mode on the watch: "Event 2 hours" and "Event 4 hours" arm with the 4 m alert distance and disarm by themselves when the time is up, unless a Warning or an Alarm is showing (#69).
- The iPhone can ask the watch to start an event (2 or 4 hours) while the watch app is open and disarmed. The watch decides; the phone can never disarm it (ADR-0008, #73).
- Visit learning on the iPhone: with Always location, each visit is stored as a rounded grid cell (about 250 m) and its arrival day, and deleted after 60 days. The phone shows how many areas it has learned and can delete them all (`PTPStore.PlaceStore`, ADR-0010, #76).
- New-area prompt: arriving in an area with fewer than 3 visit days in 60 days posts "New area · Arm PTP on your watch?". Forwarded to the watch, its "Arm" action arms the watch in normal mode. On the phone the same action only opens PTP; the phone never arms the watch (ADR-0011, #78).
- Risky and safe places: "Mark here as risky" or "Mark here as safe" on the iPhone stores the spot rounded to about 110 m (at most 20). Arriving at a risky place asks on the watch to arm; a safe place never prompts, not even as a new area (ADR-0012, #80).
- Quick-arm complication (`PTPWatchWidget`): an "Arm PTP" complication for the circular, corner and inline slots. Tapping it opens PTP on the watch and arms in normal mode when Disarmed; otherwise it leaves the state alone (#83).
- Mark as Lost hand-off: the watch's Lost screen shows four numbered steps to Mark As Lost in Find Devices, then the icloud.com/find fallback. watchOS has no supported way to open Find Devices from another app (ADR-0014, #90).
- "Export alarm log" on the iPhone: shares the alarm log as `ptp-alarm-log.csv`, with UTC times and one word per event (#94).
- iPhone Settings screen: normal and Event mode alert distances (sent to the watch, applied at its next arm, clamped to `DetectionConfig` ranges), toggles for the new-area and risky-place prompts, and the place controls (ADR-0016, #96).
- First-launch onboarding on the iPhone: watch pairing, then Bluetooth, Nearby Interaction, notifications and location, each asked after a page that gives the reason, up to 3 risky places, and a walk-away test alarm. Bluetooth and ranging start only once onboarding has run, and the risky-place monitor no longer makes iOS ask for location at launch (ADR-0017, #98).
- "I have it" is logged for tuning: the watch queues each tap that ends a Warning or an Alarm, and the iPhone writes an `ihaveit` row to the alarm log (ADR-0015, #92).
- Bluetooth-only mode: when the iPhone or watch has no UWB, or Nearby Interaction is refused, both apps say "Bluetooth only · less precise" and the watch shows signal strength instead of a distance. Detection is unchanged: signal strength already decides without a distance (ADR-0018, #100).
- iPhone siren: a full-screen red alarm and a loud two-tone sound while the app is alive. It starts only on a live Alarm message from the watch younger than `DetectionConfig.sirenFreshness` (30 s), and stops with Face ID or the passcode, or when the watch leaves Alarm. Watch states are now stamped, so a late message can't overwrite a newer state (ADR-0013, #88).
- Siren on/off in iPhone Settings: "Sound a siren on this iPhone", on by default. Off, a live Alarm from the watch leaves the iPhone quiet; the watch still alarms (ADR-0016, #102).
- Event mode "until home" on the watch and the iPhone, capped at 12 h, and every Event ends when the iPhone reports arriving at a safe place while the watch still hears it. The iPhone sends only the arrival time, never a disarm (ADR-0019, #104).
- The new-area prompt treats every place as new for the first 14 days of learning, except the owner's safe places such as home and work (`StoreConfig.placeLearningPeriod`, ADR-0011, #106).
- Gate 1 runbook (`docs/GATE1_RUNBOOK.md`): device drills and a results sheet for the three Gate 1 checks, plus the 4-hour battery run and trace recordings carried over from Gate 0. Gate 0 is closed in the plan (#110).
- Trace replay: `TraceReplayTests` runs each fixture in `Packages/PTPCore/Tests/Fixtures/` through `PTPStateMachine` as the watch drives it and checks its expected outcome; a fixture without an expectation fails. `scripts/cut_trace.py` cuts one drill out of a watch log into a fixture with time counted from arming. No fixtures yet: they come from the Gate 1 logs (#112).
- Gate 2 runbook (`docs/GATE2_RUNBOOK.md`): drills for the four Gate 2 checks and one for each Phase 2 task, with a results sheet and which drills fit around Gate 1. It replaces the Phase 2 per-PR notes in HANDOVER (#114).
- Draft App Store listing (`docs/APP_STORE_LISTING.md`): metadata, device limits and a screenshot storyboard to finalise after Gates 1 and 2 (#127).
- Draft App Review notes and an 80-second demo video shot list (`docs/APP_REVIEW_NOTES.md`, #126).
- Draft App Store Connect privacy answers, permission strings, and privacy manifest follow-up (`docs/APP_STORE_PRIVACY.md`, #125).
- Draft TestFlight tester guide (`docs/TESTER_GUIDE.md`): setup, arming, false-alarm reports and diagnostics export (#124).
- Optional tip jar: a "Support PTP" section in iPhone Settings with three StoreKit 2 consumable tips that unlock nothing, hidden when the products don't load. `PTPApp/Tips.storekit` for Simulator testing. PTP stays free (ADR-0020, #134).
- App icon for iPhone and Apple Watch from `docs/assets/icon-simple.svg`: one 1024 px sRGB PNG per target, no alpha (#135).
- `PTPAppTests` target with a StoreKit test for the tip jar: load three tips, buy one, see the thank-you. It runs from Xcode; the command line skips it because of an iOS 26 Simulator StoreKit bug (#140).
- Gate 1 drill log (`docs/drills/2026-12-04.md`): the owner's report. Gate 1 is closed by the owner's decision with the battery miss (20% in 4 h, dead at about 6 h) tracked in #149 (#148).

### Changed
- HANDOVER refreshed for the Phase 3 work: status, owner items (⌘U tip test, App Store Connect products), StoreKit CLI testing gotcha, demo launch arguments, and the resolved audit items (#142).
- `ITSAppUsesNonExemptEncryption = NO` on the iPhone and watch apps, so uploads skip the export-compliance question, and a Privacy policy link in Settings (#144).
- App Store Connect app record and the three tip products created as drafts; plan and handover list the remaining owner steps (#146).
- UI touch-up: the iPhone main screen is a list with a status hero (watch state, distance), a "Start an event" section, Settings and export rows, and the link, ranging, heartbeat and log lines under a Diagnostics disclosure. Event rows dim when the phone can't ask. Watch state screens get SF Symbols, a large distance readout and prominent "Arm" and "I have it" buttons. Both apps use the logo red #D62839 as accent colour. Runbooks and the tester guide point to the new places (#136).
- Removed the unused token exchange status and the spike-era core version from the setup subtitles (#122).
- Refreshed the handover with Gate 0 closure, Phase 1 and 2 status, and links to the device runbooks. Updated resolved audit findings (#118).
- The planned iPhone siren (2.2) also vibrates and flashes, with the iOS limits noted: no torch or screen flash in the background, and background vibration is best effort (#85).
- Gate 0 is recorded as passed on the owner's device check, with the 4-hour battery figure and the trace files still unrecorded (`docs/IMPLEMENTATION_PLAN.md`, #54).
- On-device stores (places, alarm log) will use SQLite through the system `SQLite3` library in a `PTPStore` package, not SwiftData (ADR-0005, #30).
- The iPhone shows the watch's state (Disarmed, Armed, Warning, Alarm, Lost), sent over WatchConnectivity. The watch owns the state; the phone only mirrors it (ADR-0008, #59).
- The Live Activity shows the watch's state above the ranging status and distance, and turns red while the watch reports an Alarm (#61).
- The alarm log, learned places and chosen places share the version-1 database setup in `PTPStore` (#120).

### Fixed
- iPhone alarm log entries use the watch's state timestamp, with receipt time for older watch builds that send no timestamp (#116).
- The iPhone starts its watch link at launch, not when its screen first shows. A background relaunch for a region event now publishes a safe-place arrival, so an "until home" Event can end then, and a live Alarm that wakes the app reaches the siren and the alarm log. Device drill pending (#108).
- A Nearby Interaction session that ends, and a heartbeat connection to a phone that isn't serving the heartbeat, are retried after `linkRestartDelay` (2 s) instead of at once, so a link that keeps failing can't spin until the system stops the app (#57).
- Watch: the keep-alive restarts when it ends, a suspension counts as link start-up instead of signal loss, and Alarm and Lost survive an app restart (ADR-0007 decisions 7 and 8, #51).
- `guard_bash.py` no longer blocks commands that only mention a push (`chmod +x`, `rm -f`, heredocs), and now checks every unquoted push in a command, so it also catches `git -C … push -f`, `-fu`, and pushes behind `command`, `sudo`, `then`, `xargs`, subshells, `env` or `bash -c` (#2).
