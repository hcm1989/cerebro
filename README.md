# Cerebro

Cerebro v0.4 is a local-only tracker for feeding, sleep, diapers, weight, water, notes, symptoms, medications, baby profile, growth, milestones, vaccines, appointments, and mother meals/water.

No login is required. All data stays on the device in Hive boxes (no cloud, no Firebase, no account, no FCM). Photos attached to milestones stay in the app documents folder on the device.

## Features

- Baby profile (name, birth date, optional sex / due date / gestational weeks) stored locally in Hive
- Age on Home (and corrected age if preterm). Feeding/sleep estimates blend this baby's recent interval with an age-band default (approximate, not medical advice)
- Home with large action buttons: Feeding, Sleep, Diaper, Weight, Water, plus Notes / Symptom / Medication / Health shortcuts
- Compact Home cards for the latest milestone and the next vaccine or appointment (at most two)
- Secondary Home buttons: Perfil, Crescimento, Marcos, Vacinas/Consultas, Mãe (same style as Health)
- Daily summary on Home, with next feeding and next sleep predictions (future: In Xh Ym + Around HH:mm; past estimates show as overdue, not as “next”)
- On-screen reminders for feeding interval, weigh-the-baby, and medication due; optional local notifications (including vaccine/appointment when reminder is on)
- Quiet hours 22:00–07:00 skip feeding and weigh OS alerts; medication alerts still fire
- Forms that save to local Hive storage
- History for any selected local day (today by default; previous/next or date picker), including notes, symptoms, and medications, with that day's summary totals
- Growth: height + baby weight, approximate WHO-style percentiles by sex and age in months (not medical advice)
- Milestones with category and optional on-device photo (camera or gallery)
- Vaccines (mark as given) and appointments, with optional local reminders
- Mother meals (optional kcal) and mother water, separate from baby water
- Four tabs: Home, History, Stats, Notes (Health, growth, milestones, care, and mother are Home buttons, not extra tabs)
- Light, dark, and night mode (large tap targets; high-contrast Home buttons at night)

## How to run

```bash
flutter pub get
flutter run
```

On this machine the Flutter SDK may be at `D:\Users\develop\flutter\bin\flutter.bat`.

## How to test (v0.4)

1. **Birth date and age.** Open Home → Perfil (or the age card). Set a birth date (required). Home shows age (e.g. 2 months and 4 days / 2 meses e 4 dias). If the baby is preterm (gestational weeks < 37 or born ≥14 days before due date), corrected age is shown too.
2. **Short history uses the age band.** With a birth date set, log only one or two feedings. The prediction card still shows a clock estimate (this baby's pattern plus the typical range for this age). That band is approximate, not medical advice.
3. **Milestone + photo.** Home → Marcos → add a milestone (First smile / Sat up / …). Attach a camera or gallery photo. The photo stays on the device. Home shows a compact latest-milestone card. Open the milestone again to edit title, time, notes, or photo.
4. **Vaccine given.** Home → Vacinas/Consultas → add a vaccine with a scheduled date and reminder on. Open it and tap Mark as given. It moves to history; the reminder no longer fires. Add an appointment the same way (title, time, place).
5. **Growth percentile.** Home → Crescimento. If birth date is missing, the screen asks you to set it. Add height (cm) and, if you like, a baby weight. The table (P3 / P50 / P97 by sex and age in months) is approximate, not medical advice. A logged height near the table P50 shows P50.
6. **Mother totals.** Home → Mãe. Add two meals today (optional kcal) and water (quick chips or custom). Today’s card sums kcal and ml. Baby water on Home does not count here.
7. **Feeding and History still work.** Log Feeding / Sleep / Diaper from Home. History (today by default; arrows or date picker) still lists that day’s entries and summary. Edit from History with `?id=` — the same Hive row is updated. Stats still totals feeding, sleep, diapers, and water.
8. **Overdue is not “next”.** Log feedings whose estimate is already past. The Home prediction card shows overdue copy (Atrasada cerca de Xm / Prevista para as HH:mm), never “Próxima” / Around HH:mm on a past clock. Optional next-cycle time can still appear if it is in the future.

Earlier v0.3 checks still apply: Health entries appear on History; reminder settings dismiss/snooze; night mode keeps Feeding / Sleep / Diaper large; quiet hours skip feeding/weigh OS alerts.

Automated:

```bash
flutter analyze
flutter test
```

## Where to find things

- **Health:** Home → Health, or add symptom/medication from Home
- **Growth:** Home → Crescimento (`/growth`); height form `/height`
- **Milestones:** Home → Marcos (`/milestones`); form `/milestone`
- **Vaccines and appointments:** Home → Vacinas/Consultas (`/care`); forms `/vaccine` and `/appointment`
- **Mother:** Home → Mãe (`/mother`); meal `/mother-meal`; water `/mother-water`
- **Reminders:** Home banners, and Home → settings (gear)
- **Stats:** Stats tab, or Home → Statistics
- **Notes:** Notes tab, or add from Home / History
- **Predictions:** Home card under today's summary
- **Baby profile:** Home card, or Home → settings → Baby profile. Birth date is required; due date or gestational weeks are optional (corrected age if preterm)

## Edit an entry

1. Create an entry from Home (Feeding, Sleep, Diaper, Weight, Water, Symptom, Medication, Milestone, Vaccine, Appointment, Height, Mother meal, or Mother water).
2. Open History (or Health, Growth, Marcos, Vacinas/Consultas, or Mãe).
3. Tap the entry (or the edit icon).
4. Change the date/time (weight, height, and vaccine scheduled date are date only) and Save. Cancel or back discards changes.
5. Confirm the updated time on the list. If you moved a History item to another day, use the day arrows so it stays visible. Home and Stats refresh from the same Hive record.

Data is stored locally in Hive only.
