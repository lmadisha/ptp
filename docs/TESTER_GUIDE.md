Draft (#124): finalise after Gates 1 and 2 pass.

# PTP TestFlight tester guide

PTP is designed to warn you on your Apple Watch if you leave your iPhone behind or it is taken. While armed, the watch can raise an alarm even if it loses the phone’s signal. PTP never locks your iPhone. It shows you how to mark it as lost using Apple’s Find My. [ADR-0001](adr/0001-no-programmatic-lock.md)

**Device checks are pending.** The steps below describe the intended behaviour. [Gates 1 and 2](IMPLEMENTATION_PLAN.md) still need to verify detection and the response flows on real devices.

## Install and set up

Install PTP from your TestFlight invitation on your iPhone. Pair your Apple Watch in the iPhone’s Watch app. If PTP is missing from the watch, find it under **Available Apps** in the Watch app and tap **Install**.

Open PTP on both devices. On the iPhone, tap **Get started** and follow the Bluetooth, Nearby Interaction, notifications and location pages. For place prompts, allow notifications and choose **Always** for location when iOS offers it. On **Try an alarm**, tap **Arm** on the watch and walk away from your iPhone. Return, tap **I have it** and **Disarm** on the watch, then **Done** on the iPhone. You can also choose **Skip the test**.

## Arm for an outing

- **Manual.** Tap **Arm** on the watch, or add **Arm PTP** to your watch face and tap it.
- **Event mode.** Choose **Event 2 hours**, **Event 4 hours** or **Event until home** on the watch or under **Start an event** on the iPhone with PTP open on your disarmed watch. In iPhone **Settings**, use **Mark here as safe** at home. Events can end at a marked safe place. **Event until home** has a 12-hour cap.
- **Place prompts.** Use **Mark here as risky** in iPhone **Settings** to flag a place. If **New area** or **Risky place** appears on the watch, tap **Arm** there.

## Respond to an alert

- **Warning** is orange, with a wrist tap and a countdown when available. **Alarm** is red with repeating wrist taps.
- Tap **I have it** to clear either alert and return to **Armed**. For a false alert, note the date, time, screen and what happened, such as “phone in pocket.”
- **Mark as Lost** opens **Mark your iPhone as lost**. Follow the steps to open **Find Devices** and find **Mark As Lost**. In a drill, stop at that option.

## Export and send feedback

On the iPhone, tap **Export alarm log** and use **Save to Files** in the share sheet. `ptp-alarm-log.csv` contains UTC times and event names. If your build has reading logs, find their CSVs in **Files › On My iPhone › PTP**. For watch readings, disarm and tap **Diagnostics › Send logs to phone** first.

Send your notes and the matching alarm-log entries through TestFlight feedback. Never include locations, names or other personal data.
