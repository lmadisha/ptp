# Gate 1 runbook

Exact steps for the owner to run on real devices. They answer the three Gate 1 checks in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md), plus the two Gate 0 items carried into Gate 1: the 4-hour battery run and the trace recordings. Nothing here can be done in the Simulator.

| Gate 1 check | Pass | Answered by |
|---|---|---|
| Time from separation to alert on the watch | under 5 s, median across 20 drills | Drills A and B |
| False alarms in daily use while armed | under 1 per week, over 2 weeks | Drill D |
| Alarm when airplane mode is switched on mid-session | 10 out of 10 | Drill C |
| *(carried from Gate 0)* Watch battery over 4 h armed | under 15% | Drill E |
| *(carried from Gate 0)* Trace files for the replay tests | one log per scenario | the logs from A–E |

"Alert" means the first tap on the wrist: the amber Warning screen. The Alarm (red, repeating taps) follows 5 s later if the phone is still out of range.

**Safety:** drill only with your own phone, or a helper's with their agreement. Never stage a "theft" in public where bystanders could react.

## 0. Set up (once)
1. Install the build on the iPhone (the watch app comes with it). On the iPhone, open the **Watch** app › **Available Apps** and tap **Install** next to PTP if it isn't on the watch yet.
2. Open PTP on the iPhone and finish onboarding. Allow every permission, and choose location **Always** when iOS asks later. On "Try an alarm" you can tap **Skip the test**: these drills cover it.
3. Open PTP on the watch. It should open on **Disarmed**. Tap **Arm** with the phone next to you: the Armed screen should show a distance (for example "0.6 m") within about 10 s. If it says "Bluetooth only · less precise", stop and tell me: these drills assume UWB. Tap **Disarm**.
4. On the iPhone, open **Settings** in PTP. Leave the Normal alert distance at **8 m** and the siren on.
5. Outdoors or in a long corridor, mark a start point, then **8 m** and **15 m** from it (tape measure or a measured pace).
6. Note the watch model, watchOS version, iPhone model and iOS version for the results sheet.

Before each drill session, charge both devices above 50%. Between drills: tap **I have it**, then **Disarm**, and wait 10 s.

## A. Walk away from the phone on a table (10 drills)
For drills 1–5, keep PTP on screen on the watch. For drills 6–10, press the Digital Crown after arming so PTP is off screen.
1. Put the iPhone on a table at the start point, with PTP open.
2. On the watch tap **Arm**. Wait until a distance shows.
3. Walk away at a normal pace, straight past the 8 m mark to 15 m.
4. **Timing:** a helper with a stopwatch starts it as you cross 8 m and stops it at your first wrist tap (say "now"). Without a helper, film the 8 m line and yourself with another device, say "now" at the tap, and read the gap from the video.
5. Record the time, and whether the Alarm followed about 5 s later.

## B. Helper grabs the phone and walks off fast (10 drills)
Same split: drills 1–5 with PTP on screen, 6–10 off screen.
1. Stand at the start point, phone on the table beside you. Arm the watch.
2. The helper picks up the phone and walks off briskly (don't run on a slippery floor) past 15 m.
3. Time from the phone crossing 8 m to your first wrist tap, as in A.
4. Record the time, and whether the iPhone's siren sounded.

## C. Airplane mode mid-session (10 drills)
1. Phone on the table next to you with PTP open. Arm the watch, then press the Digital Crown so PTP is off screen.
2. On the iPhone, open Control Center and turn on **Airplane Mode**. **Check that the Bluetooth icon turns off too.** iOS remembers if you once turned Bluetooth back on in airplane mode, and the Control Center button keeps Apple Watch connected even when it looks off. If the icon stays on, go to **Settings › Bluetooth** and switch it off there: the drill needs both radios really off. Record which way you did it.
3. Expected: the watch goes straight to **Alarm** (red, repeating taps), about 3 s after the radios go off. Record the seconds and the screen you got (Alarm, Warning or nothing).
4. Turn Airplane Mode off (and Bluetooth back on in Settings, if you used it), and wait for the watch to show a distance before the next drill.

## D. Two weeks of daily use (false alarms)
For 14 days, arm whenever you go out: tap **Arm**, an **Event**, or the complication. Use the phone as you normally would: pocket, bag, table, car.
- **Every unexpected wrist tap or Alarm:** note the date, time, where the phone was (which pocket, bag, table), whether PTP was on screen, and whether it was a Warning or an Alarm. Tap **I have it** as usual: the app logs that tap with its time.
- **Real alerts don't count** as false (you really left the phone), but note them too.
- At the end of each week, on the iPhone tap **Export alarm log** and send me the CSV.
- **Pass:** under 1 false Alarm per week averaged over the two weeks, so **at most 1 false Alarm in the whole 14 days**. A Warning you cancel with "I have it" before it becomes an Alarm is noted but doesn't count.

## E. 4-hour battery run (carried from Gate 0)
Run at least once. Run it on a second watch model too if you have one (the plan asks for two).
1. Charge the watch to 100% and note the time.
2. Arm, press the crown, and live normally for 4 hours with the phone with you.
3. Note the battery % at the start and after 4 hours. **Don't open PTP during the 4 hours.** Opening it restarts a stopped keep-alive and clears "Not protected", so the screen at the end can't prove it stayed armed.
4. Right after, send the logs (see below) and tell me the start and end times. I check that the watch log has readings through the whole 4 hours in one file: each launch starts a new file, so a gap or a second file means protection stopped.
5. **Pass:** under 15% used **and** continuous readings for the full 4 hours.

## Logs for the trace files
After each session (A, B, C, one day of D, and E):
1. On the watch, tap **Disarm** › **Diagnostics** › **Send logs to phone**. A transfer can take a minute.
2. On the iPhone, in Files › On My iPhone › PTP, select the `ptp-…csv` files and AirDrop them to the Mac.
3. **Don't commit them:** they are raw logs. Tell me the clock time of each drill (from the results sheet), and I'll cut anonymised traces from them (distances and times only) for `Packages/PTPCore/Tests/Fixtures/`.

## Results sheet
Copy this, fill it in, and paste it back. I log it with `/log-field-drill` and work out the medians.

```
Devices: watch ____ (watchOS __), iPhone ____ (iOS __)

A. Walk away       | # | clock time | PTP on screen? | seconds to tap | Alarm followed?
                   | 1 |            | yes            |                |
                   ...
                   |10 |            | no             |                |
B. Grab and go     | # | clock time | PTP on screen? | seconds to tap | siren sounded?
                   ...
C. Airplane mode   | # | clock time | Bluetooth off how? (icon / Settings) | seconds to Alarm | screen shown
                   ...
D. False alarms    | date | time | phone where | PTP on screen? | Warning/Alarm | notes
E. Battery         | watch | start time | start % | end time | after 4 h % | logs sent?
```
