# Cerebro

Cerebro v0.5 is an offline-first tracker for feeding, sleep, diapers, weight, water, notes, symptoms, medications, baby profile, growth, milestones, vaccines, appointments, mother meals/water/walks/sleep, plus **optional family sharing**.

Unsigned-in stays the v0.4 local-only behaviour: one family / one baby on this device. UI reads and writes **Hive only**. When you sign in with email/password and are online, `SyncService` pushes and pulls a shared family.

No Firebase. Photos attached to milestones stay in the app documents folder. Mother walk GPS is saved as a record (totals + sampled points), not live-streamed.

## Features

- Baby profile (name, birth date, optional sex / due date / gestational weeks) stored locally in Hive
- Age on Home (and corrected age if preterm). Feeding/sleep estimates blend this baby's recent interval with an age-band default (approximate, not medical advice)
- Home with large action buttons: Feeding, Sleep, Diaper, Weight, Water, plus Notes / Symptom / Medication / Health shortcuts
- Compact Home cards for the latest milestone and the next vaccine or appointment (at most two)
- Secondary Home buttons: Conta, Família, Perfil, Crescimento, Marcos, Vacinas/Consultas, Mãe (same style as Health)
- Sync chip on Home: Sincronizado / A sincronizar... / Sem rede (local)
- Daily summary on Home, with next feeding and next sleep predictions (future: In Xh Ym + Around HH:mm; past estimates show as overdue, not as “next”)
- On-screen reminders for feeding interval, weigh-the-baby, and medication due; optional **local** notifications (including vaccine/appointment when reminder is on). No remote push in v0.5.
- Quiet hours 22:00–07:00 skip feeding and weigh OS alerts; medication alerts still fire
- Forms that save to local Hive storage
- History for any selected local day (today by default; previous/next or date picker), including notes, symptoms, and medications, with that day's summary totals. When signed in, entries show **You** / **Tu** or the other caregiver’s name when sync metadata exists.
- Growth: height + baby weight, approximate WHO-style percentiles by sex and age in months (not medical advice)
- Milestones with category and optional on-device photo (camera or gallery)
- Vaccines (mark as given) and appointments, with optional local reminders
- Mother meals (optional kcal), mother water, GPS/manual walks, and mother sleep — separate from baby water
- Four tabs: Home, History, Stats, Notes (Health, growth, milestones, care, mother, account, and family are pushed routes, not extra tabs)
- Light, dark, and night mode (large tap targets; high-contrast Home buttons at night)
- Optional Supabase Auth (email/password) + one family via invite code. See [SETUP.md](SETUP.md).

## How to run

Local only (no cloud):

```bash
flutter pub get
flutter run
```

Family sharing (keys from the Supabase dashboard — never hardcode them in widgets):

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

IntelliJ Run/Debug → Flutter config → Additional run args: the same `--dart-define=...` pair. Hot reload does **not** pick up new dart-defines — full Stop + Run.

Keys are read in `lib/config/supabase_env.dart` from `--dart-define` or gitignored `lib/config/supabase_local.dart` (copy `supabase_local.example.dart`). Never commit the service_role key.

On this machine the Flutter SDK may be at `D:\Users\develop\flutter\bin\flutter.bat`.

Project setup (tables, RLS, Realtime): [SETUP.md](SETUP.md).

## How to test (v0.5)

1. **Unsigned local still works.** Do not sign in. Home → Feeding. History lists it. Chip shows Offline (local) / Sem rede (local). No fifth tab. Home still says Feeding / Alimentação.
2. **Sign up / sign in.** Home → Account (or Welcome). Create an email/password account (confirm-email off). Account shows the email. Sign out returns to local-only.
3. **A creates a family.** Signed-in user A → Family → Create family. Copy the 8-character invite code.
4. **B joins.** On a second device, user B signs up, Family → Join family, pastes the code. Both member lists show A (owner) and B.
5. **Offline feeding then sync.** Airplane mode on B. Log a feeding. Chip: Sem rede (local). Turn network on. Chip: A sincronizar... then Sincronizado. A’s History shows B’s feeding.
6. **Sleep appears on A with author.** B logs sleep. A’s History shows the sleep and B’s name (or Tu/You for your own rows). Same `record_id` is not duplicated; newer `updated_at` wins.
7. **Walk is a saved record, not a live GPS stream.** B finishes a mother walk. A later sees the saved totals and sampled points after sync — not a live map. Local reminders still fire on each device (no FCM).

Earlier v0.4 checks still apply: birth date / age, milestones + photo, vaccine given, growth percentiles, mother meals/water, Feeding + History, overdue is not “next”.

Automated (no network, no dart-define):

```bash
flutter analyze
flutter test
```

## Where to find things

- **Account / sign in:** Home → Conta (`/welcome`, `/sign-in`, `/sign-up`, `/account`), or settings
- **Family:** Home → Família (`/family`, `/family-join`)
- **Health:** Home → Health, or add symptom/medication from Home
- **Growth:** Home → Crescimento (`/growth`); height form `/height`
- **Milestones:** Home → Marcos (`/milestones`); form `/milestone`
- **Vaccines and appointments:** Home → Vacinas/Consultas (`/care`); forms `/vaccine` and `/appointment`
- **Mother:** Home → Mãe (`/mother`); meal `/mother-meal`; water `/mother-water`; walk `/mother-walk`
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

Unsigned-in data stays in Hive on this device. Signed-in family data is still written to Hive first, then synced.
