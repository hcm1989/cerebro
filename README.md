# Cerebro

Cerebro v0.2 is a local-only tracker for feeding, sleep, diapers, weight, water, and notes for baby and mother.

No login is required. All data stays on the device in Hive boxes (no cloud, no Firebase, no account).

## Features

- Home with large action buttons: Feeding, Sleep, Diaper, Weight, Water, plus a Notes quick-add
- Daily summary on Home, with next feeding and next sleep predictions underneath
- Forms that save to local Hive storage
- Today's history timeline, including notes
- Notes: per-day list, optional link to last feeding or sleep
- Stats: daily / weekly / monthly totals, averages, median feeding interval, baby g/day and g/week, weight trend, mother delta, and charts
- Four tabs: Home, History, Stats, Notes
- Light, dark, and night mode (large tap targets; high-contrast Home buttons at night)

## How to run

```bash
flutter pub get
flutter run
```

## Where to find things

- **Stats:** Stats tab, or Home → Statistics
- **Notes:** Notes tab, or add from Home / History
- **Predictions:** Home card under today's summary

Data is stored locally in Hive only.
