# Cerebro

Cerebro v0.3 is a local-only tracker for feeding, sleep, diapers, weight, water, notes, symptoms, and medications for baby and mother.

No login is required. All data stays on the device in Hive boxes (no cloud, no Firebase, no account, no FCM).

## Features

- Home with large action buttons: Feeding, Sleep, Diaper, Weight, Water, plus Notes / Symptom / Medication / Health shortcuts
- Daily summary on Home, with next feeding and next sleep predictions (including an Around HH:mm clock phrase when there is enough data)
- On-screen reminders for feeding interval, weigh-the-baby, and medication due; optional local notifications
- Quiet hours 22:00–07:00 skip feeding and weigh OS alerts; medication alerts still fire
- Forms that save to local Hive storage
- Today's history timeline, including notes, symptoms, and medications
- Health list with a day filter
- Notes: per-day list, optional link to last feeding or sleep
- Stats: daily / weekly / monthly totals, averages, median feeding interval, baby g/day and g/week, weight trend, mother delta, and charts
- Four tabs: Home, History, Stats, Notes (Health is a Home button, not a fifth tab)
- Light, dark, and night mode (large tap targets; high-contrast Home buttons at night)

## How to run

```bash
flutter pub get
flutter run
```

On this machine the Flutter SDK may be at `D:\Users\develop\flutter\bin\flutter.bat`.

## How to test (v0.3)

1. Add a symptom and a medication from Home; they appear on History (and Health).
2. Log several feedings; Home shows the next feeding prediction (and Around HH:mm when there is enough data).
3. Open Reminder settings (gear on Home). Keep the feeding reminder on — after the interval an on-screen banner appears. Enable local notifications to also get an OS alert (quiet hours 22:00–07:00 skip feeding/weigh alerts; medication still fires). Dismiss hides until the underlying event changes; Snooze 30 min hides feeding/weigh banners.
4. Open a health entry from History or Health, edit the time or delete it.
5. Turn on night mode: Home still shows Feeding / Sleep / Diaper with large targets.

Automated:

```bash
flutter analyze
flutter test
```

## Where to find things

- **Health:** Home → Health, or add symptom/medication from Home
- **Reminders:** Home banners, and Home → settings (gear)
- **Stats:** Stats tab, or Home → Statistics
- **Notes:** Notes tab, or add from Home / History
- **Predictions:** Home card under today's summary

## Edit an entry

1. Create an entry from Home (Feeding, Sleep, Diaper, Weight, Water, Symptom, or Medication).
2. Open the History tab (or Health for symptoms and medications).
3. Tap the entry (or the edit icon).
4. Change the date/time (weight is date only) and Save. Cancel or back discards changes.
5. Confirm the updated time on History. If you moved it to another day, use the day arrows so it stays visible. Home and Stats refresh from the same Hive record.

Data is stored locally in Hive only.
