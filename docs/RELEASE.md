# Release runbook

How a version gets from `develop` to TestFlight and the App Store. The owner runs the signing and upload steps; agents prepare the PRs.

Merging to `main` does not ship anything. CI only tests and builds. The store build is archived and uploaded from Xcode.

## Versions

- `MARKETING_VERSION` (for example `1.0.0`) and `CURRENT_PROJECT_VERSION` (the build number) are set once, at the project level of `PTP.xcodeproj`. Every target inherits them, which App Store Connect requires: the watch app and both extensions must match the iPhone app. Don't set either on a target.
- Versions follow [Semantic Versioning](https://semver.org/). The git tag is `v<version>`, for example `v1.0.0`.
- The build number must go up with every upload, even for the same version. Leave **Manage Version and Build Number** ticked when distributing from Xcode, and it raises the uploaded build for you; the source stays as it is.

## One-time signing setup (owner)

The team ID is not committed, because the repo is public.

1. Create `Local.xcconfig` in the repo root (git ignores it) with one line, `DEVELOPMENT_TEAM = <team ID>`. The ID is at developer.apple.com → Account → Membership details.
2. Close and reopen the project in Xcode so it picks the file up.
3. Don't pick the team in Xcode's Signing & Capabilities tab: that writes it into `project.pbxproj`. If Xcode shows a team there already, it comes from `Local.xcconfig`, through `Signing.xcconfig`.
4. Check that the developer portal has these, or let automatic signing create them on the first archive:

| Bundle ID | Capabilities |
|---|---|
| `com.lmadisha.ptp` | App Groups (`group.com.lmadisha.ptp`) |
| `com.lmadisha.ptp.LiveActivity` | App Groups (`group.com.lmadisha.ptp`) |
| `com.lmadisha.ptp.watchkitapp` | HealthKit |
| `com.lmadisha.ptp.watchkitapp.widget` | none |

## Each release

1. **Release PR into `develop`** (`chore/<issue>-release-<version>`):
   - Set `MARKETING_VERSION` if this release changes it.
   - In `CHANGELOG.md`, rename `[Unreleased]` to `[<version>] - <YYYY-MM-DD>` and add an empty `[Unreleased]` above it.
2. **Promotion PR** from `develop` into `main`. Merge it once CI is green.
3. **Tag** the `main` merge commit, then push the tag:

   ```bash
   git fetch origin && git tag -a v1.0.0 origin/main -m "PTP 1.0.0"
   ```

   ```bash
   git push origin v1.0.0
   ```

4. **Archive** on a clean checkout of the tag (`git switch --detach v1.0.0`): in Xcode choose the `PTPApp` scheme and **Any iOS Device**, then **Product → Archive**. The watch app and both extensions are embedded.
5. **Upload**: Organizer → **Distribute App → App Store Connect**, with **Manage Version and Build Number** ticked.
6. **TestFlight**: once processing finishes, add the build to the beta group. App Store submission waits for Gate 3 ([implementation plan](IMPLEMENTATION_PLAN.md)).

A TestFlight build between releases can skip steps 1–3: archive from `develop` and let Xcode raise the build number.
