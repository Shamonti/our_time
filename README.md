# Our Time

Log time spent together on one Android phone and share a weekly summary to WhatsApp. All data stays on the device.

## Run

```powershell
$env:Path = "D:\PROJECTS\tools\flutter\bin;$env:Path"
flutter emulators --launch Medium_Phone_API_37.0   # or plug in a phone with USB debugging
flutter run
```

To install on a phone without a cable session, run `flutter build apk --release` and copy `build\app\outputs\flutter-apk\app-release.apk` to the phone.

## Test

Automated (week maths, day splitting, overlap rules, report text):

```powershell
flutter test
```

Manual checklist:

1. **Timer:** on Home, tap Start Together, wait a minute, then tap Stop. A snackbar shows the saved time, and This week / Sessions update.
2. **Timer survives a kill:** start the timer, swipe the app away from Recents (or run `adb shell am force-stop com.ourtime.our_time`), then reopen it. It is still running from the same start time.
3. **Fix the start time:** while the timer runs, tap "Started … · change" and pick an earlier time. The elapsed time jumps to match.
4. **Manual add:** on Sessions, tap Add, pick a start and end time, and Save. The session appears at the top of the list.
5. **Overlap blocked:** add another session that overlaps the first. A red "Overlaps …" message appears and nothing is saved. A session that starts exactly when another ends is allowed.
6. **Edit and delete:** tap a session, change its times, and Save. Then open it again and tap Delete.
7. **Midnight split:** add a session from Sun 23:00 to Mon 01:00. In Report, that week shows 1h on Sunday, and the next week (› arrow) shows 1h on Monday.
8. **Share:** in Report, tap Share week and choose WhatsApp (or any app). The text lists Mon to today, with "(so far)" on today.
9. **Offline:** turn on airplane mode, close the app fully and reopen it. The rounded font still shows and everything works.
