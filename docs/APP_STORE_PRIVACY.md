Draft (#125): finalise after Gates 1 and 2 pass.

# App Store Connect App Privacy answers

Expected public-release label **Data Not Collected**. In App Store Connect, answer **No** to the data collection question. Apple treats data as collected when the app transmits it off-device and the developer or an integrated third-party partner can access it beyond the time needed to serve the request. PTP has no backend, remote database, or app network calls. The paired iPhone and Apple Watch exchange data with each other for app features. The developer has no automatic access to that data. [Apple's App Privacy details](https://developer.apple.com/app-store/app-privacy-details/) · [ADR-0002](adr/0002-local-only-data.md) · [Architecture](ARCHITECTURE.md)

## Data types

| App Store Connect data type | Collected? | Reason |
|---|---|---|
| Contact Info | No | PTP has no account or contact-details form in the documented onboarding and settings flow. [ADR-0017](adr/0017-first-launch-onboarding.md) · [ADR-0016](adr/0016-settings-on-iphone-distances-to-watch.md) |
| Health & Fitness | No | The Phase 0 HealthKit keep-alive option requests write permission for workouts only. The code requests no read permission and saves no workout. The fallback device test is pending. [Privacy — Permissions](PRIVACY.md#permissions) · [KeepAlive.swift](../PTPWatch/KeepAlive.swift) · [Plan](IMPLEMENTATION_PLAN.md#02-distance-spike) |
| Financial Info | No | PTP has no payment or financial-data collection flow. Optional tips are In-App Purchases handled by Apple through StoreKit; PTP never sees payment details. [ADR-0020](adr/0020-free-app-with-storekit-tip-jar.md) [Plan](IMPLEMENTATION_PLAN.md#32-store-readiness) · [ADR-0002](adr/0002-local-only-data.md) |
| Location — Precise Location | No | The iPhone processes location fixes locally. A marked safe or risky place is stored at three decimal places (about 110 m), which still meets Apple's precise-location threshold. The rounded position stays on the iPhone in SQLite and iOS region monitoring. The watch can receive a safe-place arrival time without coordinates or a place identifier. [Privacy — Stored data](PRIVACY.md#data-the-app-stores) · [ADR-0012](adr/0012-risky-and-safe-places.md) · [ADR-0019](adr/0019-event-ends-at-a-safe-place.md) · [Apple's data types](https://developer.apple.com/app-store/app-privacy-details/#data-type) |
| Location — Coarse Location | No | Learned visits are stored as a grid cell about 250 m across and an arrival day. The visit rows stay in SQLite on the iPhone. [Privacy — Stored data](PRIVACY.md#data-the-app-stores) · [ADR-0010](adr/0010-place-visits-as-rounded-cells.md) |
| Sensitive Info | No | The siren uses the system's device-owner authentication. PTP receives the authentication result and has no biometric data to send. [Siren.swift](../PTPApp/Siren.swift) · [ADR-0013](adr/0013-iphone-siren-on-live-alarm.md) |
| Contacts | No | The app's permission list has no address-book access. Emergency-contact messaging is outside v1. [Privacy — Permissions](PRIVACY.md#permissions) · [Plan](IMPLEMENTATION_PLAN.md#later-not-in-v1) |
| User Content | No | PTP has no in-app content upload or support submission. The alarm CSV goes to the system share sheet, where the owner chooses its destination. [Privacy — Sharing](PRIVACY.md#sharing) · [ContentView.swift](../PTPApp/ContentView.swift) |
| Browsing History | No | The Lost screen gives instructions for using Apple's Find Devices or web fallback. PTP does not record browsing. [ADR-0014](adr/0014-guided-mark-as-lost-handoff.md) |
| Search History | No | Marking a place uses a location fix where the owner stands. There is no place search. [ADR-0012](adr/0012-risky-and-safe-places.md) |
| Identifiers | No | The Nearby Interaction discovery token and Bluetooth heartbeat ID identify sessions. The discovery token goes over WatchConnectivity, and the random heartbeat ID changes at each iPhone app launch. PTP sends neither to a developer or partner. [Privacy — Stored data and permissions](PRIVACY.md#data-the-app-stores) · [PTPApp.swift](../PTPApp/PTPApp.swift) |
| Purchases | No | Optional tips (consumable In-App Purchases) are processed by Apple. PTP stores no purchase, receipt or tip state and sends nothing to the developer, who sees only aggregate sales in App Store Connect. [ADR-0020](adr/0020-free-app-with-storekit-tip-jar.md) [Plan](IMPLEMENTATION_PLAN.md#32-store-readiness) · [ADR-0002](adr/0002-local-only-data.md) |
| Usage Data | No | Onboarding and settings stay in app storage. The iPhone's alarm history can record an “I have it” tap as a local timestamp and event label. PTP has no analytics upload. [Privacy — Stored data](PRIVACY.md#data-the-app-stores) · [ADR-0015](adr/0015-log-i-have-it-from-the-watch.md) · [ADR-0002](adr/0002-local-only-data.md) |
| Diagnostics | No | PTP has no crash-reporting or diagnostics upload. Reading logs are local CSVs, and WatchConnectivity copies watch logs to the paired iPhone only on request. The alarm log is local SQLite with a user-initiated CSV export. [Privacy — Stored data and sharing](PRIVACY.md#data-the-app-stores) · [ADR-0006](adr/0006-test-build-reading-log.md) |
| Surroundings | No | Nearby Interaction measures phone–watch separation. PTP does not scan the surroundings or send measurements to a server. [Architecture](ARCHITECTURE.md) · [ADR-0004](adr/0004-detection-uwb-plus-ble.md) |
| Body | No | The ranging and heartbeat paths use device-to-device distance and signal strength. PTP does not record or transmit hand or head motion. [Architecture](ARCHITECTURE.md) · [ADR-0009](adr/0009-signal-strength-without-uwb.md) |
| Other Data | No | Event times and arm state stay on the owner's devices. Live Activity updates are local to the iPhone and have no push server. [Privacy — Stored data](PRIVACY.md#data-the-app-stores) |

The iPhone stores learned areas, marked places, and alarm history in file-protected SQLite stores configured for exclusion from iCloud backup. “Export alarm log” opens the system share sheet for `ptp-alarm-log.csv`, which contains UTC timestamps and event labels only. The owner chooses whether and where to save or send it. A shared copy is outside PTP's 30-day alarm-history retention. The export's device drill is pending. [Privacy — Stored data and sharing](PRIVACY.md#data-the-app-stores) · [ADR-0005](adr/0005-sqlite-for-on-device-data.md) · [AlarmHistory.swift](../PTPApp/AlarmHistory.swift) · [Plan](IMPLEMENTATION_PLAN.md#23-settings-and-onboarding)

TestFlight feedback and crash reports use Apple's beta feedback channel. The developer can view feedback in App Store Connect. Phase 3 also plans to review logs that testers choose to share. Recheck the answers if the public build or its support process adds a route for submitting data to the developer. The repo still wires up reading logs on both targets, so their planned removal or move to an explicit export before public release is pending. [Apple's TestFlight feedback guide](https://developer.apple.com/help/app-store-connect/test-a-beta-version/view-tester-feedback/) · [Plan](IMPLEMENTATION_PLAN.md#31-testflight-beta) · [ADR-0006](adr/0006-test-build-reading-log.md) · [iPhone view](../PTPApp/ContentView.swift) · [Watch view](../PTPWatch/ContentView.swift)

## Permission purpose strings

The table lists the strings in the app plists and the `INFOPLIST_KEY_` build settings. The two extensions have no `NS…UsageDescription` entries. Onboarding is designed to explain permissions before requesting them. The Gate 2 device checks for onboarding and location behaviour are pending. [iPhone Info.plist](../PTPApp/Info.plist) · [Watch Info.plist](../PTPWatch/Info.plist) · [Xcode project](../PTP.xcodeproj/project.pbxproj) · [ADR-0017](adr/0017-first-launch-onboarding.md) · [Plan](IMPLEMENTATION_PLAN.md#gate-2)

| Key | Target | Exact text |
|---|---|---|
| `NSBluetoothAlwaysUsageDescription` | iPhone and Apple Watch | PTP uses Bluetooth to check that your iPhone is still near your Apple Watch. Nothing is sent anywhere else. |
| `NSNearbyInteractionUsageDescription` | iPhone and Apple Watch | PTP measures the distance between your iPhone and Apple Watch so it can warn you if they are separated. The distance stays on your devices. |
| `NSLocationWhenInUseUsageDescription` | iPhone | PTP learns which areas you visit often, so it can ask to arm when you are somewhere new. Areas are rounded and stay on your iPhone. |
| `NSLocationAlwaysAndWhenInUseUsageDescription` | iPhone | PTP learns which areas you visit often, so it can ask to arm when you are somewhere new. Areas are rounded and stay on your iPhone. |
| `NSFaceIDUsageDescription` | iPhone | PTP asks for Face ID so only you can stop the siren. |
| `NSHealthShareUsageDescription` | Apple Watch | PTP starts a workout session only to keep the watch app running while armed. It doesn't read or save health data. |
| `NSHealthUpdateUsageDescription` | Apple Watch | PTP starts a workout session only to keep the watch app running while armed. It doesn't read or save health data. |

App Review Guideline 5.1.1 requires an accessible privacy policy link in App Store Connect and in the app, and clear purpose strings. Settings links to [PRIVACY.md on `main`](https://github.com/lmadisha/ptp/blob/main/docs/PRIVACY.md) (#144); use the same URL in App Store Connect, and promote `develop` to `main` before submission so it shows the current policy. Use the stored-data, sharing, and deletion details in `PRIVACY.md` when reviewing the policy. Check that the location strings also explain the use of marked places before submission. [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/#privacy) · [Privacy](PRIVACY.md) · [ADR-0012](adr/0012-risky-and-safe-places.md)

## Privacy manifest follow-up

Both app targets ship a `PrivacyInfo.xcprivacy` (#132) declaring the one required-reason API category in direct use, user defaults, with reason `CA92.1`. StoreKit adds no category. Verify the manifests in the release archive before upload. [Apple's required-reason API guidance](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)

| Apple API category | Source scan |
|---|---|
| User defaults | `UserDefaults.standard` and SwiftUI `@AppStorage` keep iPhone settings and the onboarding flag; [VisitLearner.swift](../PTPApp/VisitLearner.swift) also reads that flag and debug launch arguments. `UserDefaults.standard` keeps watch alert distances, arm mode, event times, and latched Alarm or Lost state. Review `NSPrivacyAccessedAPICategoryUserDefaults` for both app targets. [iPhone settings](../PTPApp/SettingsView.swift) · [Onboarding](../PTPApp/OnboardingView.swift) · [Watch session](../PTPWatch/WatchSession.swift) |
| File timestamps | No direct file timestamp APIs found, including `creationDate`, `modificationDate`, and `stat`/`fstat`. The stores set file protection and backup exclusion. The reading log records app event times using `Date.now`. [AlarmHistory.swift](../PTPApp/AlarmHistory.swift) · [ReadingLog.swift](../Shared/ReadingLog.swift) |
| System boot time | No direct `systemUptime` or `mach_absolute_time` use found. The watch measures elapsed session time with `ContinuousClock`. [WatchSession.swift](../PTPWatch/WatchSession.swift) |
| Disk space | No direct disk-space queries found, including volume-capacity keys, `attributesOfFileSystem`, and `statfs`. |
| Active keyboards | No direct `activeInputModes` use found. |

Gate 1 field results and Gate 2 device drills are pending. Confirm the answers against the public-release build once both gates pass. [Implementation plan](IMPLEMENTATION_PLAN.md)
