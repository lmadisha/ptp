# ADR-0018: Bluetooth-only mode is the signal-strength path, detected and labelled

- **Status:** Proposed
- **Date:** 2026-12-01

## Context
Some iPhones and watches have no UWB chip (`NISession.deviceCapabilities.supportsPreciseDistanceMeasurement` is false), and an owner can refuse Nearby Interaction. Then no distance ever arrives. ADR-0009 already decides by the heartbeat's signal strength whenever there is no fresh UWB distance, and a session with no distance at all is stale from the start, so detection already works on Bluetooth alone (`SignalStrengthTests.aWeakSignalWithoutUWBWarnsThenAlarms`). Nothing told the owner: the phone showed a raw "not available" line and the watch an empty distance with a progress bar. The plan (2.3) asks for a Bluetooth-only mode "labelled as less precise".

## Decision
1. **No new detection logic.** Bluetooth-only is ADR-0009's signal-strength path. `PTPCore` and `DetectionConfig` don't change; there are no separate thresholds.
2. **Automatic, no owner toggle.** A device is Bluetooth-only when it lacks UWB or Nearby Interaction ends with `userDidNotAllow` or `unsupportedPlatform` (`Ranging.isUnavailable`).
3. **Each device tells the other** with one yes/no in the application context (`bluetoothOnly`), so both label the mode whichever device lacks UWB, and a watch with UWB whose phone has none doesn't wait for a token for ever. It's a label only: the watch alarms the same without it (hard rule 5).
4. **Labelled on both devices:** the iPhone main screen says "Bluetooth only · less precise" and why; the watch's Armed screen shows that line and the signal strength instead of a distance and progress bar.

## Consequences
- Event mode's 4 m means nothing without UWB: it uses the same −85/−70 dBm levels as normal mode.
- The provisional levels (ADR-0009) decide everything here, so false and missed alarms are likelier than with UWB until the #67 drills tune them.
- A refusal is noticed only once Nearby Interaction ends the session; turning it back on needs a relaunch.
- Revisit with an owner toggle if Gate 0's battery check fails and Bluetooth-only becomes the fallback for everyone.
