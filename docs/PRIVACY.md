# Privacy

**Summary:** PTP has no servers. Everything it stores stays on your iPhone and Apple Watch, and nothing is sent to us or anyone else. Optional tips are processed by Apple through StoreKit.

Both apps ship a privacy manifest declaring no tracking, no collected data and UserDefaults reason `CA92.1`.

## Data the app stores
| Data | Why | Where | How long |
|---|---|---|---|
| Settings: the two alert distances, whether PTP asks to arm in new areas and at risky places, and whether the iPhone sounds the siren. No location | To work the way you set it up | iPhone app storage; the watch keeps a copy of the alert distances, sent over the WatchConnectivity link (ADR-0016) | Until you delete the app |
| Whether you finished onboarding (one yes/no flag) | So the setup pages show only once | UserDefaults on the iPhone | Until you delete the app |
| Arm mode on the watch (normal or event) | So the watch stays armed and can alarm without the phone if the app restarts | UserDefaults on the watch | Until disarm or marking the phone as lost |
| The watch's state (one word: disarmed, armed, warning, alarm or lost) and the time the watch sent it | So the iPhone can show what the watch is doing, ignore a late copy of an older state, and sound the siren only for a fresh Alarm (ADR-0013) | Handed to the system's WatchConnectivity link, which keeps the latest value on your iPhone and watch | Replaced on every state change; removed from each device when you delete PTP on that device |
| The start and end time of a running event on the watch | So Event mode ends when you chose, also after the watch app restarts | UserDefaults on the watch | Until the event ends, you disarm, or you mark the phone as lost. If an Alarm is showing when the event ends, until you leave the Alarm |
| While your iPhone is inside one of your safe places, the time it entered. Not which place, and no coordinates | So the watch can end an Event when you get home (ADR-0019) | Handed to the system's WatchConnectivity link, which keeps the latest value on your iPhone and watch; the iPhone keeps it in memory only | Removed when the iPhone leaves the safe place or the iPhone app restarts, and from each device when you delete PTP on it |
| Alarm or Lost state on the watch | So an Alarm isn't cleared when the watch app restarts | UserDefaults on the watch | Until the owner leaves that state |
| Place areas you visit: for each visit, a grid cell about 250 m across and the day you arrived. No exact coordinates, no times of day, no departures (ADR-0010) | To tell when you're somewhere unfamiliar | iPhone only, in an on-device SQLite database that's file-protected and not backed up to iCloud | Each visit is deleted 60 days after its day, the next time the app opens or records a visit. "Delete learned places" removes them all |
| Safe places and risky places you mark where you stand: whether it is risky or safe, and its position rounded to 3 decimal places (about 110 m). No names, no times (ADR-0012) | To ask to arm when you arrive at a risky place, and never at a safe one | iPhone only, in an on-device SQLite database that's file-protected and not backed up to iCloud, and in iOS region monitoring on the iPhone | Until you remove them ("Remove chosen places") |
| Alarm history: the watch's timestamps for when an Alarm began and ended, and one word for each (the watch's state: alarm, armed, warning, lost or disarmed). If the watch sends no timestamp, the iPhone uses the time it received the state (ADR-0013). Also the time you tapped "I have it" on the watch, with the word ihaveit (ADR-0015). No distance and no location | To tune detection and show you past alerts | iPhone only, in an on-device SQLite database that's file-protected and not backed up to iCloud | Deleted once older than 30 days, the next time the app opens or logs an event |
| Phone–watch distance | To detect separation | In the app's memory, plus the test-build reading log in the next row | Not kept by the app, apart from that log |
| Reading log (test builds, Phase 0): the time, the distance, the signal (UWB or Bluetooth), whether the app was in front or in the background, the battery level, and on the watch the Bluetooth signal strength of the heartbeat. No location, no names, no device identifiers | To measure whether the watch and phone can stay armed for hours, and to record test traces | A CSV file per app launch in the app's Documents folder on each device, not backed up to iCloud. The iPhone's folder shows in the Files app. The watch's files are copied to the iPhone only when you tap "Send logs to phone" | Until you delete the file or the app. The log is removed from the app before public release; after that, distance is written only to diagnostics you export yourself |
| Latest distance, ranging state and the watch's state (one word) shown in the Live Activity. Anyone holding the locked phone can read it, including a red "Alarm" | So you can see the link on the Lock Screen and in the Dynamic Island while the phone is locked | Handed to the system's Live Activity on your iPhone (no push server, nothing leaves the phone) | Replaced on every update; the system removes it when the activity ends or is dismissed (at most 8 hours, plus up to 4 hours on the Lock Screen after ending) |
| Nearby Interaction discovery token (a random identifier for one ranging session; no location or personal data) | So the phone and watch can find each other to measure distance | Handed to the system's WatchConnectivity link, which keeps the latest token on your iPhone and watch and passes it to the other device | Replaced by each new ranging session; removed when you delete the app |
| Whether each device can measure distance (one yes/no, sent only when it can't) | So the other device can show "Bluetooth only" too | Handed to the system's WatchConnectivity link, which keeps the latest value on your iPhone and watch | Replaced on every update; removed when you delete the app |

## Permissions
| Permission | Used for | If you refuse |
|---|---|---|
| Nearby Interaction | Measuring the distance between phone and watch | PTP switches to Bluetooth-only mode, labelled as less precise: it judges by signal strength instead of distance (ADR-0018) |
| Location (Always) | New-area prompt and risky or safe places | Event mode and manual arming still work |
| Notifications | New-area prompt (asked during onboarding, after its reason, or when place learning starts; the notification says only "New area" and carries no place) and alarms | No new-area prompt; places are still learned. Alarms only show while the app is open |
| Bluetooth | A heartbeat between your iPhone and watch. The watch asks once per interval, and the phone answers with a random session ID plus a counter, so the watch notices when the phone is gone. The session ID is new every time the app starts, isn't stored, and is shared with the watch only over its private link. Any nearby Bluetooth device could read that random ID, but it identifies nothing and changes every launch | Distance falls back to UWB only; the heartbeat signal is lost |
| Health (workouts, write only) | Phase 0 spike: a workout session is started only to keep the watch app running while armed. No health data is read, and no workout is saved to Health. | The workout keep-alive mode can't start; the extended-runtime mode still works |

## Sharing
- Nothing is shared automatically.
- **Export diagnostics** saves a file on your phone. It goes to the developer only if you choose to send it.
- **Export alarm log** (iPhone) opens the share sheet with `ptp-alarm-log.csv`: the alarm history's times (UTC) and words, nothing else. PTP sends it nowhere; where it goes is your choice in the share sheet. A copy you save or send is outside PTP's 30-day deletion.

## Optional tips
Apple processes tips through StoreKit. PTP stores no purchases, receipts or tip state and sends no purchase information to the developer. The developer sees aggregate sales in App Store Connect.

## Your control
- Delete all learned places with "Delete learned places" on the iPhone (Settings › Places once settings exist).
- Deleting the app removes all of its data.

## Legal
The app follows the Protection of Personal Information Act (POPIA) by processing location data only on the device and only for the stated purpose.

*Have this reviewed before publishing; it is not legal advice.*
