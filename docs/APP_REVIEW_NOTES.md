Draft (#126): finalise after Gates 1 and 2 pass.

# App Review notes

Copy the text inside the block into App Store Connect. It is **3,305 characters**, including spaces and line breaks, excluding the fences and the final line break.

```text
PTP (Phone Theft Prevention) is an iPhone and Apple Watch app. When armed, the watch checks for separation from the iPhone and decides when to warn or alarm locally, without waiting for a message from the phone.

Apple Watch runtime. The watch app declares the physical-therapy session type and starts a WKExtendedRuntimeSession when the watch arms and stops it when the armed session ends. The purpose is to give the watch time to monitor the link and run its own alarm logic when the wrist is lowered. The current build also exposes a separate workout runtime experiment under Diagnostics. Normal arming uses extended runtime. The experiment reads no Health data and saves no workout.

iPhone background modes. The audio mode is for the audible alarm. The siren uses AVAudioEngine with the playback audio session category and starts the siren only if enabled and the app receives a fresh, live Alarm from the watch. It uses the current system volume. Starting audio when iOS wakes the app in the background is pending a device check.

The location mode serves two optional place features with Always location. Core Location visit monitoring is used to learn unfamiliar areas from rounded cells and arrival days. CLMonitor watches for safe and risky places the owner marks. Arrivals can prompt the owner to arm at a risky or unfamiliar place, while safe places suppress those prompts. Delivery of the place prompts on devices is pending.

Device link and Live Activity. Nearby Interaction measures UWB distance on supported hardware, with discovery tokens exchanged over WatchConnectivity. A separate Bluetooth Low Energy heartbeat runs alongside it. The watch can use its signal strength when there is no fresh UWB reading and can alarm if both signals are lost. The iPhone starts and updates the Live Activity locally, with no push server. It shows ranging status, available distance and the watch's last reported state on the Lock Screen and in the Dynamic Island on supported iPhones. It supports background ranging on the iPhone.

Privacy and response. PTP uses public APIs and does not lock the iPhone. The watch's Mark as Lost button shows steps to follow in Apple's Find Devices app. PTP has no server and sends no app data off the owner's devices automatically. Place data stays on the iPhone. The paired devices exchange link and state data locally. The owner chooses whether and where to share exported logs.

Review with both devices. Install PTP on an iPhone and its paired Apple Watch. Open both apps, follow iPhone onboarding and allow Bluetooth and, on supported hardware, Nearby Interaction. Location can be skipped for this drill. At Try an alarm, tap Arm on the watch, leave the iPhone in place and walk away with the watch. Look for Warning and Alarm. Walk back and tap I have it and then Disarm, or tap Mark as Lost from Alarm to see the Find Devices steps. The full walk-away drill and hand-off timing are pending Gates 1 and 2.

Review with one device. On an iPhone without a paired watch, choose Continue anyway at the watch setup step and Skip the test on the Try an alarm page. You can open Settings and see the main screen with no watch state or distance. On the watch alone, you can inspect Arm and Diagnostics from the Disarmed screen. The separation test needs both devices.
```

## Demo video shot list (80 seconds)

Record on a paired iPhone and Apple Watch after the [Gate 1](GATE1_RUNBOOK.md) and [Gate 2](GATE2_RUNBOOK.md) drills pass. Use test devices and a plain backdrop. Keep names, account details, locations and unrelated notifications out of frame. Use the actual app states from the drills.

| Time | Scene | What to show |
|---|---|---|
| 0–12 s | Setup and arm | Show both devices with PTP open. Show the iPhone's Bluetooth and Nearby Interaction onboarding pages, then cut to **Arm** on the watch and the Armed screen with a distance reading. |
| 12–25 s | Wrist down, phone locked | Lock the iPhone with its side button, lower the wrist and move a short way while staying in range. Wake the Lock Screen and film the PTP Live Activity with the distance and last reported watch state. |
| 25–45 s | Walk away | Leave the iPhone in place. Walk away wearing the watch and film **Warning**, the countdown and **Alarm** as they appear. Record the watch screen close enough to read it. |
| 45–60 s | Phone siren | Use a separate take with the iPhone app in the foreground. Record the red **PTP alarm** screen and the actual siren audio after a live watch Alarm. Tap **Stop siren** and cut before any passcode entry or personal details appear. |
| 60–73 s | Mark as Lost | On the watch's Alarm screen, tap **Mark as Lost**. Hold on PTP's four instructions. End the shot there. |
| 73–80 s | Location is optional | Show the iPhone onboarding location page with **Not now** and the explanation of on-device place learning. |

## Before finalising

- Update the notes against the submission build and recalculate the character count. Check whether the Diagnostics workout experiment and test-build reading logs are still present. [ADR-0006](adr/0006-test-build-reading-log.md) calls for removing the reading logs before public release.
- Record the device results before confirming detection timing, false-alarm rate, runtime or battery duration, background siren startup, place prompts or the time to reach Mark as Lost. The [implementation plan](IMPLEMENTATION_PLAN.md) tracks the pending checks.

## Repo references

- Watch runtime and alarm in [watch Info.plist](../PTPWatch/Info.plist), [KeepAlive.swift](../PTPWatch/KeepAlive.swift), [WatchSession.swift](../PTPWatch/WatchSession.swift) and [DiagnosticsView.swift](../PTPWatch/DiagnosticsView.swift).
- iPhone background modes in [iPhone Info.plist](../PTPApp/Info.plist), [Siren.swift](../PTPApp/Siren.swift), [VisitLearner.swift](../PTPApp/VisitLearner.swift) and [PlaceWatcher.swift](../PTPApp/PlaceWatcher.swift).
- Ranging and Live Activity in [Ranging.swift](../Shared/Ranging.swift), [TokenExchange.swift](../Shared/TokenExchange.swift), [HeartbeatSender.swift](../PTPApp/HeartbeatSender.swift), [HeartbeatReceiver.swift](../PTPWatch/HeartbeatReceiver.swift), [LiveActivityController.swift](../PTPApp/LiveActivityController.swift) and [PTPLiveActivityBundle.swift](../PTPLiveActivity/PTPLiveActivityBundle.swift).
- Review flow and privacy in [OnboardingView.swift](../PTPApp/OnboardingView.swift), [ContentView.swift](../PTPApp/ContentView.swift), [StateScreens.swift](../PTPWatch/StateScreens.swift), [PRIVACY.md](PRIVACY.md) and the [ADR index](adr/README.md).
