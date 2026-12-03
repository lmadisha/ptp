# Gate 2 runbook

Exact steps for the owner to run on real devices. They answer the four Gate 2 checks in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md), and give each Phase 2 task the drill it waits for before it is ticked. Nothing here can be done in the Simulator.

| Check or task | Pass | Drill |
|---|---|---|
| **Gate 2:** Alarm to Mark as Lost screen | under 15 s, 10 of 10 | G1 |
| **Gate 2:** new-area prompt on arrival somewhere new | 9 of 10 test visits | G2 |
| **Gate 2:** Event mode auto-disarms at home | 10 of 10 | G3 |
| **Gate 2:** works with location refused | Event mode and manual arming work | G4 |
| 2.1 Event mode, from watch and phone | as described | T1 |
| 2.1 Visit learning | the count matches your places | T2 |
| 2.1 New-area prompt, edge cases | as described | T3 (with G2) |
| 2.1 Risky and safe places | as described | T4 |
| 2.1 Quick-arm complication | as described | T5 |
| 2.2 iPhone siren | as described | T6 |
| 2.2 Mark as Lost hand-off | see G1 | G1 |
| 2.2 "I have it" is logged | as described | T7 |
| 2.3 Settings | as described | T8 |
| 2.3 Onboarding | no prompt before its page; the test alarm is received | T9 |
| 2.3 Export alarm log | as described | T10 |
| 2.3 Bluetooth-only mode | Warning, then Alarm, without UWB | T11 |

**Safety:** drill only with your own phone, or a helper's with their agreement. Never stage a "theft" in public where bystanders could react.

## Fitting it around Gate 1
Gate 1's drill D has you armed every day for 14 days, so several drills here ride along on those outings:
- **During the 14 days:** G2, G3, T2, T3, T4. They need you to arrive at places, which you do anyway.
- **One session at home (about an hour):** G1, T1, T5, T6, T7, T8, T10.
- **One separate session, not on a day you count for drill D:** G4 and T11. Both change permissions; T11 changes how detection works. Put the permissions back afterwards.

## 0. Set up (once)
1. Use the build you installed for Gate 1. If you did Gate 1's setup, onboarding is done. Note whether any iOS prompt appeared before its onboarding page, and whether you ran or skipped the test alarm (T9).
2. On the iPhone, open PTP › **Settings**:
   - Tap **Learn places** and allow location. iOS offers "While Using App" first. Later it asks on its own whether to keep allowing PTP in the background: choose **Change to Always Allow**. If the button reads "Allow location “Always” in Settings", tap it and choose **Always**.
   - At home, tap **Mark here as safe**. Do the same at work if you want it to count as safe.
   - Leave **In new areas** and **At risky places** on, and the siren on.
3. Allow notifications for PTP (Settings › Notifications › PTP) if you refused them in onboarding.
4. Note the watch model, watchOS version, iPhone model and iOS version for the results sheet.

Place names on the results sheet are enough ("café", "station"). Never write addresses or coordinates.

## Gate 2 checks

### G1. Alarm to Mark as Lost screen (10 drills)
**Don't actually turn Mark As Lost on in these drills.** It locks your iPhone and suspends Apple Pay. The check ends when the switch is on screen.
1. Phone on a table, PTP open. Arm the watch and wait for a distance.
2. Walk away past 15 m until the watch alarms (red, repeating taps).
3. Start a stopwatch at the first Alarm tap (or film it, as in Gate 1).
4. On the watch tap **Mark as Lost** and follow the four steps on screen: press the Digital Crown, open Find Devices, tap your iPhone.
5. Stop the stopwatch when the iPhone's **Mark As Lost** option shows on the watch. Back out of Find Devices and open PTP: it shows the Lost screen. Tap **Done** to return to Disarmed.
6. Record the seconds, and any step whose wording doesn't match what your watchOS shows.

**Pass:** under 15 s in all 10.

### G2. New-area prompt (10 test visits, during the 14 days)
A test visit is arriving somewhere that isn't marked safe and staying 15 minutes or more, with the watch on **Disarmed**, worn, and the phone locked. For the first 14 days of learning, every place except safe ones counts as new.
1. On arrival, don't open PTP. Wait.
2. Expected: the watch shows "New area · Arm PTP on your watch?" with **Arm**. Tap **Arm**: PTP opens on Armed (normal, 8 m). Disarm when you like.
3. Record: date, place (name only), minutes from arrival to the prompt, or "none".

**Pass:** a prompt on at least 9 of 10 visits. A visit where you didn't stay 15 minutes doesn't count; note it but leave it out.

### G3. Event auto-disarms at home (10 runs, during the 14 days)
Needs home marked safe (setup step 2).
1. At least 200 m from home, open PTP on both devices and tap **Event until home** on the watch (or the iPhone). The Armed screen says "Event · until home".
2. Go home with the phone in your pocket. You can leave PTP in the background on the iPhone.
3. Expected: within a minute or so of arriving, the watch taps and shows Disarmed.
4. Record the time from the front door to the tap, or "no disarm".

Do at least one of the 10 runs this way, and mark it on the sheet:
- **iPhone app swiped away:** before leaving, open PTP on the iPhone, then swipe it away in the app switcher, and don't open it again until you're home.

**Pass:** disarmed at home in 10 of 10.

Once, also start an **Event 2 hours** away from home and walk home before it ends: it should end at home too.

### G4. Location refused (one session, not a drill D day)
1. On the iPhone: Settings › Privacy & Security › Location Services › PTP › **Never**. Relaunch PTP on both devices.
2. **Manual arming:** on the watch tap **Arm**, wait for a distance, and walk away past 8 m: Warning, then Alarm. Tap **I have it**, **Disarm**.
3. **Event from the watch:** tap **Event 2 hours**: Armed, "Event · ends" two hours ahead, and the Warning comes at about 4 m. Disarm.
4. **Event from the phone:** with PTP open on the watch on Disarmed, tap **Event 2 hours** on the iPhone: the watch arms. Disarm.
5. Put location back to **Always**.

**Pass:** steps 2–4 all work.

## Phase 2 task drills

### T1. Event mode (home session)
1. Watch on Disarmed. Tap **Event 2 hours**: "Event · ends" shows a time two hours ahead.
2. Walk away from the phone: the Warning comes at about **4 m**, not 8 m. Tap **I have it**.
3. Force-quit PTP on the watch and reopen it: the same end time shows.
4. Leave it armed past the end time (go about your day): afterwards it reads Disarmed. If an Alarm is showing when the time is up, it stays until you tap **I have it**, then the watch disarms with a tap.
5. **From the phone:** with PTP open on both devices and the watch on Disarmed, the iPhone's Event buttons are enabled. Tap **Event 2 hours**: the watch arms, the phone reads "Watch: Armed" and greys the buttons. Disarm on the watch.
6. Press the crown so PTP is off screen on the watch: the phone's Event buttons should be greyed out.

### T2. Visit learning (during the 14 days)
After two days of going to at least three places and staying 15+ minutes at each, open PTP › Settings on the iPhone. Record the "Places learned" count and how many distinct places you stayed at. They should be about the same.

### T3. New-area prompt, edge cases (with G2)
- Dismiss one prompt instead of tapping Arm: the watch stays Disarmed.
- On one prompt, tap **Arm** on the iPhone (phone unlocked) instead of the watch: only PTP on the phone opens; the watch stays Disarmed.
- Arriving home never prompts.
- About 14 days after your first visit to a non-safe place, a place visited on 3 or more different days stops prompting. Note the first day it didn't.

### T4. Risky and safe places (during the 14 days)
1. At a place you want armed every time (not home), tap **Mark here as risky** in Settings: "Risky places: 1". Nothing prompts while you're there.
2. Walk at least 300 m away, lock the phone, keep the watch on Disarmed, and come back.
3. Expected: the watch shows "Risky place · Arm PTP on your watch?" with **Arm**; tapping it arms. Record minutes from arriving.
4. Turn **At risky places** off in Settings and repeat steps 2–3: no prompt. Turn it back on.
5. At the end of Gate 2 only (G3 needs home): **Remove chosen places** sets both counts to 0.

### T5. Quick-arm complication (home session)
1. Long-press the watch face › **Edit** › complications page › pick a slot › PTPWatch › **Arm PTP**. Press the crown.
2. With PTP closed and on Disarmed, tap the complication: PTP opens on **Armed**. Tap it again while armed: nothing changes.
3. Record how long PTP takes to open, and whether the complication fits your usual face.

### T6. iPhone siren (home session)
Volume up, silent switch on. PTP open on both devices.
1. Arm the watch and walk away with the watch, leaving the phone, until it alarms. Expected: the iPhone shows the red PTP alarm and sounds the siren within a second or two. Tap **Stop siren**: Face ID asks first.
2. Repeat, but tap **I have it** on the watch: the iPhone siren stops by itself.
3. Repeat with the iPhone locked and PTP in the background: record whether the siren sounds, and whether the alarm shows when you unlock.
4. Swipe PTP away on the iPhone, arm the watch and walk away until it alarms: record whether the iPhone sounds the siren without being opened, and whether opening PTP shows **Stop siren**.
5. Force-quit the iPhone app, raise an Alarm, then open the app more than 30 s later: no siren.
6. Settings › **Sound a siren on this iPhone** off, then repeat step 1: the watch alarms, the iPhone stays quiet with no red screen. Turn it back on.

### T7. "I have it" is logged (home session)
Note "Alarm log: N events" on the iPhone (under **Diagnostics**).
1. Arm, walk away until the Warning, tap **I have it**: N goes up by 1.
2. Raise an Alarm and tap **I have it**: N goes up by 3 (alarm, ihaveit, armed).
3. Close the phone app, raise a Warning, tap **I have it**, then reopen the phone app: N goes up by 1.

### T8. Settings (home session)
1. iPhone › Settings › Alert distance › **Normal** to **5 m**. Arm on the watch and walk away: the Warning comes past about 5 m.
2. Disarm. Close the watch app, set Normal back to **8 m**, open the watch app and arm: back to 8 m.
3. Event mode distance: set it to 3 m, start **Event 2 hours**, walk away: the Warning comes at about 3 m. Set it back to 4 m.

### T9. Onboarding (last, after every other drill)
If in your Gate 1 setup you finished onboarding with the test alarm (the page read "Alarm received"), record that and the two notes below, and skip the reinstall.

Otherwise, at the very end of Gate 2: reinstalling deletes your learned places, marked places and alarm log, so do it only once everything else is recorded.
1. Delete PTP from the iPhone and install the same build again. Onboarding shows on first launch.
2. Tap through every page. On **Try an alarm**, open PTP on the watch, tap **Arm**, put the phone down and walk away: the watch warns, then alarms, and the phone page reads **Alarm received**. Tap **I have it** and **Disarm** on the watch, then **Done** on the phone.
3. Relaunch PTP: onboarding must not show again.

Record whether any iOS prompt came before its own onboarding page, whether "Alarm received" showed, and whether onboarding showed again after a relaunch.

### T10. Export alarm log (home session, after T6–T7)
Tap **Export alarm log** › Save to Files. Open `ptp-alarm-log.csv`: a `time,event` header, then one line per event, oldest first, times in UTC. Don't send it to me if it holds anything you'd rather keep; the event names and times are enough on the sheet.

### T11. Bluetooth-only mode (separate session, not a drill D day)
1. iPhone: Settings › Privacy & Security › Nearby Interactions › PTP **off**. Relaunch PTP on both devices.
2. The iPhone shows "Bluetooth only · less precise" in orange. Arm the watch: its Armed screen shows the same line and "Signal … dBm", with no distance or bar.
3. Press the crown, put the phone down, and walk 20 m away: Warning, then Alarm, from signal strength. Record roughly how far you were at the Warning.
4. Phone in a pocket for 3 minutes, armed: no alarm expected.
5. Turn Nearby Interactions back **on**.

## Results sheet
Copy this, fill it in, and paste it back. I log it with `/log-field-drill`.

```
Devices: watch ____ (watchOS __), iPhone ____ (iOS __)

G1. Mark as Lost    | # | seconds | wording mismatch?
                    | 1 |         |
                    ...
G2. New area        | # | date | place (name) | minutes to prompt or "none"
G3. Home disarm     | # | date | seconds door→tap or "no disarm" | iPhone app swiped away?
                    | 2 h Event walked home: ended at home? __
G4. Location off    | manual arm __ | Event from watch __ | Event from phone __
T1. Event mode      | 4 m warning __ | end time kept after force-quit __ | ended by itself __ | from phone __ | greyed off screen __
T2. Learning        | areas counted __ | places stayed at __
T3. Prompt edges    | dismiss __ | phone Arm __ | no prompt at home __ | stopped prompting on day __
T4. Risky/safe      | prompt __ (minutes __) | toggle off = no prompt __ | remove __
T5. Complication    | opens Armed __ | seconds to open __
T6. Siren           | 1 __ | 2 __ | 3 __ | 4 __ | 5 __ | 6 __
T7. I have it log   | +1 __ | +3 __ | +1 later __
T8. Settings        | 5 m __ | back to 8 m __ | Event 3 m __
T9. Onboarding      | early prompt? __ | Alarm received __ (Gate 1 setup or reinstall) | showed again? __
T10. Export         | file as described __
T11. Bluetooth-only | label both screens __ | Warning at about __ m | pocket no alarm __
```
