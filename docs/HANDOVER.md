# Handover

For the next AI agent (or human) picking up PTP. Read **AGENTS.md** first; every rule there still applies. This file adds what isn't written anywhere else: where things stand, what's next, and the practical gotchas. Last updated: 2026-12-03 (Phase 3 work, #142).

## Where things stand
- **Gate 0** closed on 2026-12-03 by the owner's decision (#110). The 4-hour battery run and trace recordings moved into Gate 1.
- **Phase 1** code is built. Task 1.1 trace replay is built (#112) and stays unticked until the Gate 1 logs are added as fixtures.
- **Phase 2** tasks are built and stay unticked until the owner's drills in [GATE2_RUNBOOK.md](GATE2_RUNBOOK.md):
  - Event mode (#104, building on #69 and #73).
  - Visit learning (#76).
  - New-area prompt and the 14-day learning period (#78, #106).
  - Risky and safe places (#80).
  - Quick-arm complication (#83).
  - iPhone siren (#88).
  - Mark as Lost hand-off (#90).
  - "I have it" logging (#92).
  - Settings and the iPhone siren toggle (#96, #102).
  - Onboarding (#98).
  - Alarm log export (#94).
  - Bluetooth-only mode (#100).
- **Phase 3** (store readiness, all merged into `develop` on 2026-12-03):
  - Drafts to finalise after Gates 1 and 2 pass: tester guide (#124), App Store privacy answers (#125), App Review notes (#126), listing copy (#127).
  - Privacy manifests for both apps (#132), app icon from the logo (#135), UI touch-up with a status hero and the logo red accent (#136; design concept from Google Stitch, reviewed against the HIG).
  - Pricing: free with an optional tip jar (ADR-0020, #134) and a StoreKit test (`PTPAppTests`, #140).
- **Open device follow-ups:** #57 (background watch operation) and #67 (signal-strength fallback) still await drills.
- **Apple Developer portal:**
  - Registered on the owner's team: App Group `group.com.lmadisha.ptp`, and App IDs `com.lmadisha.ptp` and `com.lmadisha.ptp.LiveActivity` (both with App Groups linked), plus `com.lmadisha.ptp.watchkitapp`.
  - The team ID is deliberately **not** committed, because the repo is public. The owner sets it in a git-ignored `Local.xcconfig`, included by `Signing.xcconfig` (#153). Don't set it in Xcode's Signing tab.
  - Not in the list above: `com.lmadisha.ptp.watchkitapp.widget`. Automatic signing should create it on the first archive.
  - Versions, tags, archiving and upload: [RELEASE.md](RELEASE.md).
- **First TestFlight build** (2026-12-07, owner): PTP 1.0.0 (build 1) uploaded to App Store Connect from `32c2ba2` on the #153 branch, before merge and without a tag. Apple confirmed receipt and is processing it for TestFlight. The next upload needs build 2 or higher.

## Next tasks, in order
1. **Gate 0 is closed** (2026-12-03, owner's decision, #110). Its unmeasured items, the 4-hour battery run and the trace recordings, moved into Gate 1.
2. **Gate 1 is closed** (2026-12-04, owner's decision, #148; [drill log](drills/2026-12-04.md)). Battery missed: 20% in 4 h, dead at about 6 h, on a watch the owner says may drain faster. #149 tracks it; don't take the Bluetooth-only fallback unless #149 fails. Drill D's 14 days and the trace recordings are still to come: cut traces from any watch logs with `scripts/cut_trace.py` (TESTING §2).
3. **Gate 2 is being tested** by the owner with [GATE2_RUNBOOK.md](GATE2_RUNBOOK.md) (build `fd3c73b` installed 2026-12-04). Several of its drills ride along on drill D's 14 days. Log its sheet the same way, then tick the Phase 2 tasks that passed.
4. **Owner items for Phase 3:** run `TipJarTests` with ⌘U in Xcode and confirm it passes. The App Store Connect app record exists (Apple ID 6842663517, SKU `ptp-ios`) and the three tips are drafts. Update the legal entity details and sign the Paid Apps Agreement in App Store Connect. Tips can't load in a release build until it's signed. Add a review screenshot of the purchase sheet to each tip and submit the tips with version 1.0.
5. **After both gates pass:** finalise the Phase 3 drafts, then open the `develop` → `main` promotion PR (the owner chose to wait for the gates).

## Device checks the owner still owes
- [GATE1_RUNBOOK.md](GATE1_RUNBOOK.md) covers detection, daily use, the 4-hour battery run and trace collection.
- [GATE2_RUNBOOK.md](GATE2_RUNBOOK.md) covers the Phase 2 drills and results sheet.
- [GATE0_RUNBOOK.md](GATE0_RUNBOOK.md) records the original spike checks.

Checks still needed alongside the runbooks:

- **#49:** After a link-loss Alarm, tap "I have it", force-quit and reopen the watch app, and verify it restores normal Armed mode and stays armed once the link returns. Repeat the link-loss check with the wrist lowered.
- **#50:** Verify the repeating Alarm haptic and sound with the wrist lowered and with the watch in silent mode.
- **#51:** With the phone nearby, leave the wrist down past the keep-alive limit. Check for the "Not protected" line and a tap when protection stops, then verify reopening clears the line and leaves the watch Armed. Repeat with airplane mode switched on after suspension and check for Alarm within about 10 s of raising the wrist. Force-quit and reopen in Alarm and in Lost to verify each state survives and the Alarm haptic resumes.
- **#57:** Keep the phone within 2 m for 15 minutes with the watch armed and wrist lowered. Note the keep-alive line and "Last beat" in Diagnostics. Send the watch CSV and check for continuous heartbeat rows in one file. If it stops again, connect the iPhone to the Mac so the watch logs sync.
- **#59:** Time the iPhone's "Watch:" state as it changes from Disarmed to Armed to Alarm. Repeat the Alarm with the wrist lowered and the phone app in the background. Check the phone's last reported state after force-quitting the watch app.
- **#61:** With the phone locked, verify the Live Activity shows Disarmed, Armed, then red on Alarm. Tap "I have it" and check that the red clears. Record how long each change takes.
- **#65:** Check that an Alarm adds one entry, and that reopening the phone app during the same Alarm adds no duplicate. Repeat with the phone locked in a pocket and confirm the Alarm and return to Armed are logged.
- **#67:** With PTP off screen, keep the phone in a shoulder bag for 3 minutes and check for no alert, then try 1 minute behind a wall and check for an alert. For the 20 m walk-away, wait 20 s and repeat. Also try a walk-away with the wrist lowered without pressing the crown, and press the crown during an on-screen Warning to check that Alarm still follows. If a pocket or bag drill alarms, tap "I have it" and check for no repeat over 2 minutes with the phone still there. Collect the watch logs as in Gate 1.

## Workflow as actually run (see AGENTS.md for the rules)
- **Roles:** Claude Opus plans and reviews; **Codex GPT-6.2 Sol implements** (the owner's choice); Claude Haiku captures Simulator evidence.
- **Codex CLI:** it ships inside the ChatGPT app, already signed in:
  `/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex exec -m gpt-6.2-sol -c model_reasoning_effort=medium -s workspace-write [--add-dir <spec dir>] -C <repo> -o <last-msg file> "<prompt>"`
  - Tell it: don't commit, push or switch branches.
  - Run it with `< /dev/null`. With stdin open (as in a background shell) it prints "Reading additional input from stdin..." and waits forever.
  - **Its sandbox can't run `xcodebuild` or `swift build`**, because Xcode can't write its caches. The reviewer runs every build.
- **Codex cloud review** (the `chatgpt-codex-connector` bot) runs automatically **only when a PR is opened**.
  - After each push, comment `@codex review`.
  - Its state is in the `codex-review-state` HTML comment on the PR, and findings arrive as inline comments.
  - It has found real bugs on most PRs. Verify each finding, fix it, reply on the thread, then resolve it.
- **CI:** `macos-26` (arm64) runners are often short of capacity. "The job was not acquired by Runner … after multiple attempts" is GitHub capacity, not your code. Re-run with `gh run rerun <id> --failed`. CI runs on PRs and on pushes to `develop`/`main` only (see the #23 audit entry).
- **Merge conflicts:** almost every PR adds an entry at the top of `docs/audit-findings.md` and `CHANGELOG.md`. Merge `develop` into the branch and keep both entries; the audit log is newest first.
- **Graphify after every merge** (`/graphify . --update`):
  - It **skips any file with "token" in its name** as possibly secret, which catches `Shared/TokenExchange.swift`. That file has no secrets, so extract it by hand.
  - `graphify-out/` is gitignored and machine-local.

## Simulator notes
- **StoreKit testing:** `xcodebuild test` from the command line does not load `.storekit` files on the iOS 26.3 and 26.5 Simulators (`SKTestSession … SKInternalErrorDomain Code=3`, Apple feedback FB22237318), so `TipJarTests` skips there. Run it with ⌘U in Xcode. Also, apps installed with `simctl` never use the scheme's StoreKit configuration, so the Support PTP section stays hidden in that case.
- **Demo launch arguments (Debug only):** iPhone `-onboardingFinished YES -demoWatchState armed|alarm|…`; watch `-demoDistance 9` (Warning lasts a few seconds before Alarm, so capture it with a fast `simctl io … screenshot` loop) or `-demoRSSI 90`.
- **Paired Simulators:** iPhone 17 Pro and Apple Watch Series 11 (46 mm) are paired with `xcrun simctl pair`.
  - WatchConnectivity works between them.
  - `bootstatus` can take up to 5 minutes.
- **Nearby Interaction in the Simulator:** it reports support, issues tokens and "ranges" at a constant **0.0 m**. That proves the code paths, never real distance.
- **WatchConnectivity keeps the last application context** even after the other app is uninstalled. `TokenExchange` ignores a stored token unless the counterpart is installed.

## XcodeGen spec (copy of the working spec)
`PTP.xcodeproj` is the source of truth. It was generated with XcodeGen 2.48 from this spec, which was kept outside the repo. To change targets:
1. Save the spec below outside the repo.
2. Edit it.
3. Run `xcodegen generate --spec <path> --project-root <repo> --project <repo>`.
4. Review the `.pbxproj` diff.

Or edit the project in Xcode and stop using the spec. Fix the absolute path in `postGenCommand` for your machine. The `ActivityShared` source entries belong to #29.

```yaml
name: PTP
options:
  bundleIdPrefix: com.lmadisha
  createIntermediateGroups: true
  # Let Xcode supply bundle metadata. Keep only the explicit background modes here.
  postGenCommand: >-
    /usr/libexec/PlistBuddy
    -c 'Delete :CFBundleDevelopmentRegion'
    -c 'Delete :CFBundleExecutable'
    -c 'Delete :CFBundleIdentifier'
    -c 'Delete :CFBundleInfoDictionaryVersion'
    -c 'Delete :CFBundleName'
    -c 'Delete :CFBundlePackageType'
    -c 'Delete :CFBundleShortVersionString'
    -c 'Delete :CFBundleVersion'
    /ABSOLUTE/PATH/TO/ptp/PTPApp/Info.plist
configFiles:
  Debug: Signing.xcconfig
  Release: Signing.xcconfig
settings:
  base:
    SWIFT_VERSION: "6.0"
    SWIFT_STRICT_CONCURRENCY: complete
    CODE_SIGN_STYLE: Automatic
    GENERATE_INFOPLIST_FILE: YES
    MARKETING_VERSION: "1.0.0"
    CURRENT_PROJECT_VERSION: "1"
packages:
  PTPCore:
    path: Packages/PTPCore
targets:
  PTPApp:
    type: application
    platform: iOS
    deploymentTarget: "18.4"
    sources: [PTPApp, Shared, ActivityShared]
    info:
      path: PTPApp/Info.plist
      properties:
        UIBackgroundModes: [audio, location]
    entitlements:
      path: PTPApp/PTPApp.entitlements
      properties:
        com.apple.security.application-groups: [group.com.lmadisha.ptp]
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.lmadisha.ptp
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
        INFOPLIST_KEY_NSNearbyInteractionUsageDescription: "PTP measures the distance between your iPhone and Apple Watch so it can warn you if they are separated. The distance stays on your devices."
        INFOPLIST_KEY_NSSupportsLiveActivities: YES
        INFOPLIST_KEY_UILaunchScreen_Generation: YES
        INFOPLIST_KEY_UIApplicationSceneManifest_Generation: YES
        INFOPLIST_KEY_UISupportedInterfaceOrientations: UIInterfaceOrientationPortrait
        TARGETED_DEVICE_FAMILY: "1"
    dependencies:
      - package: PTPCore
      - target: PTPWatch
        embed: true
      - target: PTPLiveActivity
        embed: true
  PTPWatch:
    type: application
    platform: watchOS
    deploymentTarget: "11.0"
    sources: [PTPWatch, Shared]
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.lmadisha.ptp.watchkitapp
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
        INFOPLIST_KEY_NSNearbyInteractionUsageDescription: "PTP measures the distance between your iPhone and Apple Watch so it can warn you if they are separated. The distance stays on your devices."
        INFOPLIST_KEY_WKCompanionAppBundleIdentifier: com.lmadisha.ptp
        INFOPLIST_KEY_WKApplication: YES
    dependencies:
      - package: PTPCore
  PTPLiveActivity:
    type: app-extension
    platform: iOS
    deploymentTarget: "18.4"
    sources: [PTPLiveActivity, ActivityShared]
    entitlements:
      path: PTPLiveActivity/PTPLiveActivity.entitlements
      properties:
        com.apple.security.application-groups: [group.com.lmadisha.ptp]
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.lmadisha.ptp.LiveActivity
        INFOPLIST_FILE: PTPLiveActivity/Info.plist
        INFOPLIST_KEY_CFBundleDisplayName: PTP
        SKIP_INSTALL: YES
        TARGETED_DEVICE_FAMILY: "1"
schemes:
  PTPApp:
    build:
      targets: {PTPApp: all}
    run: {config: Debug}
  PTPWatch:
    build:
      targets: {PTPWatch: all}
    run: {config: Debug}
```

## Open audit items
See `docs/audit-findings.md` (status `open`). The spike status lines, `tokenStatus` and `PTPCore.version` are gone (#122, #136). What remains depends on device logs or a later feature, for example the `location` background mode, to remove if Phase 2 changes course.

## Owner-only settings, not done
- **Branch protection** for `main` and `develop`, requiring `CI / test`. For example:
  `gh api -X PUT repos/lmadisha/ptp/branches/develop/protection -F required_status_checks[strict]=true -f 'required_status_checks[contexts][]=test' -F enforce_admins=false -F required_pull_request_reviews=null -F restrictions=null`
- **Accepting ADR-0004.** ADR-0005 was accepted on 2026-11-24.
