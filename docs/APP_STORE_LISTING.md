Draft (#127, #151). Finalise after Gate 2 and the physical-device listing captures.

# App Store listing

Counts include spaces, punctuation and line breaks inside the copy. Copy the text inside each block.

## App name (28/30 characters)

```text
PTP - Phone Theft Prevention
```

## Subtitle (23/30 characters)

```text
Watch Separation Alerts
```

## Keywords (99/100 characters)

```text
alarm,proximity,distance,range,uwb,siren,loss,warning,event,haptic,wireless,stolen,pickpocket,thief
```

## Promotional text (132/170 characters)

```text
Arm PTP when you head out. If your iPhone goes out of range, your Apple Watch is designed to warn you and guide you to Mark as Lost.
```

## Description (1828/4000 characters)

```text
Arm PTP on your Apple Watch when you head out. Choose a two-hour, four-hour or until-home Event, or arm manually. While armed and running, the watch is designed to warn you when your iPhone goes out of range and raise an alarm if it stays away. If the link drops, the watch can raise its own alarm without waiting for a message from your iPhone.

If you allow location, PTP can ask on your watch to arm when you arrive somewhere new or at a place you marked as risky, and it never asks at a place you marked as safe. Learned areas are rounded and stay on your iPhone.

PTP does not lock your phone itself. From the watch alarm, tap Mark as Lost for a guided hand-off to Find My. Open Find Devices on your watch, select your iPhone and turn on Mark as Lost yourself. You can also use Find My on another device.

The optional iPhone siren can sound only while PTP is running on the phone and receives a fresh alarm message from the watch. PTP cannot raise your iPhone's system volume. Siren behaviour when the phone is locked or iOS wakes PTP in the background is pending device testing.

Everything PTP stores stays on your iPhone and Apple Watch. PTP has no servers and never shares your data outside those devices automatically. If you export your alarm log, you choose where to share it.

Requires an iPhone with iOS 18.4 or later and a paired Apple Watch with watchOS 11 or later. Precise distance requires ultra wideband (UWB) on both devices and Nearby Interaction permission. If either device lacks UWB or you decline that permission, PTP uses Bluetooth-only mode. It judges range by signal strength, which is less precise than measuring distance.

Watch alert timing, false alarms and Bluetooth-only behaviour are pending device testing.

PTP is free. Optional tips in Settings support its development and unlock nothing.
```

## Screenshot storyboard

Use the current release candidate with test data. Keep captions outside the app UI on a plain, consistent background. Check that the captions and controls are readable at thumbnail size. Use test devices without personal names, locations or account details on screen.

| # | Caption | Screen in the current code | Capture |
|---|---|---|---|
| 1 | See a separation warning | Apple Watch [`WarningView`](../PTPWatch/StateScreens.swift) shows the distance, alarm countdown and “I have it”. | **Real devices.** Capture during a Gate 1 walk-away drill on a UWB pair while a distance is visible. |
| 2 | Respond from your watch | Apple Watch [`AlarmView`](../PTPWatch/StateScreens.swift) shows “I have it” and “Mark as Lost”. | **Real devices.** Capture the alarm from the Gate 1 drill. |
| 3 | Get steps to mark it lost | Apple Watch [`LostView`](../PTPWatch/StateScreens.swift) gives the Find Devices steps and a fallback. | **Real devices.** Capture PTP's guidance after tapping “Mark as Lost” in the Gate 2 hand-off drill. Frame the Find Devices steps and the entire Done button. Scroll if needed and keep the instructions legible. |
| 4 | Choose an event duration | iPhone [`ContentView`](../PTPApp/ContentView.swift) shows the Event choices. | **Real devices.** Capture the enabled choices with PTP open on a paired, disarmed watch during the Gate 2 Event drill. |
| 5 | See the iPhone alarm | iPhone [`SirenView`](../PTPApp/ContentView.swift) shows “PTP alarm” and “Stop siren”. | **Real devices.** Capture the foreground view after a live watch alarm in the Gate 2 siren drill. |
| 6 | Set your alert distance | iPhone [`SettingsView`](../PTPApp/SettingsView.swift) shows distance controls for Normal and Event mode. | **Simulator is suitable** for the static controls. Use the default settings and frame the Alert distance section. |

### Draft artwork

The approved concepts use flat ivory and charcoal backgrounds, a red accent, and short headlines above the device. The landscape Stitch PNGs are internal colour and typography references with illustrated Watch controls, including a Dismiss button. Keep these concepts out of the App Store screenshot submission. [Light warning concept](app-store-mockups/light-warning-concept.png) · [Dark alarm concept](app-store-mockups/dark-alarm-concept.png)

Build the final cards from the running app's UI and use the storyboard captions exactly. Check that the status-bar clocks are consistent across the final cards.

The portrait simulator cards are layout references. They show the Watch separation warning with an injected distance, the alarm, and the restored Mark as Lost guidance. The iPhone siren card uses the existing debug launch option. The paired iPhone simulator left its Event controls disabled, so the draft Event card uses the enabled two- and four-hour controls on the Watch. The release storyboard above calls for the enabled iPhone controls from the device drill. [#151](https://github.com/lmadisha/ptp/issues/151)

## Sources and release checks

- Watch warnings and independent alarm logic follow [ADR-0007](adr/0007-state-machine-signal-rules.md), [ADR-0008](adr/0008-watch-owns-session-state.md) and [`WatchSession`](../PTPWatch/WatchSession.swift). The [Gate 1 runbook](GATE1_RUNBOOK.md) covers separation, signal loss, false alarms, battery and traces. Alert speed, reliability and battery life are pending.
- [ADR-0001](adr/0001-no-programmatic-lock.md) rules out locking the phone. [ADR-0014](adr/0014-guided-mark-as-lost-handoff.md) specifies the guided steps. Hand-off timing is pending. [ADR-0013](adr/0013-iphone-siren-on-live-alarm.md) specifies the siren limits.
- [Privacy](PRIVACY.md) and [ADR-0002](adr/0002-local-only-data.md) describe local storage and user-directed sharing. [ADR-0004](adr/0004-detection-uwb-plus-ble.md) and [ADR-0018](adr/0018-bluetooth-only-mode.md) describe the requirements and Bluetooth fallback.
- The [implementation plan](IMPLEMENTATION_PLAN.md) and [Gate 2 runbook](GATE2_RUNBOOK.md) track device checks for Event mode, place prompts, the hand-off, siren, settings and Bluetooth-only mode. Arrival prompts and Event auto-disarm at a safe place are pending device checks. Finalise the copy and choose release captures after the remaining device checks.
