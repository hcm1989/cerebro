# Cerebro v0.5 contract

Package name: `cerebro`. App title: **Cerebro**.

v0.5 **extends** v0.4 (which extends v0.3, which extends v0.2, which extends v0.1). Do not replace or rebuild v0.1–v0.4 models, forms, Home, Stats, Notes, Health, baby profile, mother walk/sleep, or Hive boxes. Every v0.1, v0.2, v0.3, and v0.4 API below remains required.

## Stack

Flutter, hive + hive_flutter, flutter_riverpod, go_router, fl_chart, intl, uuid, Material 3, flutter_local_notifications, timezone, flutter_timezone, image_picker, path_provider, geolocator, wakelock_plus, supabase_flutter, connectivity_plus.

If hive / hive_flutter fail to resolve on SDK 3.13, use hive_ce + hive_ce_flutter (same TypeAdapter API).

Do **not** use hive_generator, build_runner, or riverpod_generator. Hand-written Hive TypeAdapters and plain flutter_riverpod (`Notifier` / `NotifierProvider` / `Provider`).

Required pubspec dependencies (keep existing; v0.5 adds `supabase_flutter` and `connectivity_plus`):

- `flutter_local_notifications`
- `timezone`
- `flutter_timezone`
- `image_picker`
- `path_provider`
- `geolocator`
- `wakelock_plus`
- `supabase_flutter`
- `connectivity_plus`

v0.4 is local only. v0.5 adds optional Supabase Auth + Postgres + Realtime (see v0.5). No Firebase. Photos stay on the device (`Milestone.photoPath` is a local filesystem path).

Do **not** add unrelated pubspec dependencies. Do **not** add Firebase packages.

UI language: English and European Portuguese (`en`, `pt` / `pt_PT`). Integrator owns arb files if you are a feature agent.

Comments: short and factual. Prefer clarity over cleverness.

## Out of scope

Firebase, FCM (unless trivial), Fourier analysis, ML libraries, PDF, hive_generator, build_runner, riverpod_generator, multiple babies, public profiles, live GPS sharing of walks, smart home.

v0.4 was local-only (no login, cloud, or family). v0.5 adds Supabase email/password, one family, and Hive-first sync — not Firebase. Magic link is out of scope; email/password only. One backend only: Supabase.

Remote / push notifications stay out of scope in v0.5. **Local** notifications (feeding interval, medication `nextDoseAt`, and optional vaccine/appointment reminders) remain in scope.

Do **not** add a fifth bottom-nav tab. Do **not** change Hive typeIds 0–16 or existing TypeAdapter field order (that corrupts boxes). Do **not** add `updatedAt`/`createdBy` fields to existing adapters (sync metadata is a new type). Do **not** add a subject flag to `WaterEntry`; mother water is a new type.

## Hive

TypeIds:

| Type         | typeId |
|--------------|--------|
| Feeding      | 0      |
| SleepSession | 1      |
| Diaper       | 2      |
| WeightEntry  | 3      |
| WaterEntry   | 4      |
| Note         | 5      |
| Symptom      | 6      |
| Medication   | 7      |
| BabyProfile  | 8      |
| Milestone    | 9      |
| Vaccine      | 10     |
| Appointment  | 11     |
| HeightEntry  | 12     |
| MotherMeal   | 13     |
| MotherWater  | 14     |

Append typeIds **9–14** only. Never reuse or reorder 0–8.

Boxes: `feedings`, `sleeps`, `diapers`, `weights`, `waters`, `notes`, `settings`, `symptoms`, `medications`, `baby_profiles`, `milestones`, `vaccines`, `appointments`, `heights`, `mother_meals`, `mother_waters`.

Settings box keys (string / bool / int / double):

- `themeMode` (string: `system` | `light` | `dark`)
- `nightMode` (bool)
- `locale`
- `feedingReminderEnabled` (bool, default `true` — on-screen only until notifications are enabled)
- `feedingReminderHours` (double, default `3`)
- `weighReminderEnabled` (bool, default `true`)
- `weighReminderDays` (int, default `7`)
- `notificationsEnabled` (bool, default `false` until the user enables)
- `quietHoursStart` (int hour, legacy)
- `quietHoursEnd` (int hour, legacy)
- `quietHoursMode` (`auto` | `manual`, default `auto`)
- `quietHoursStartMinutes` (int, default `30` = 00:30)
- `quietHoursEndMinutes` (int, default `480` = 08:00)
- `learnedNightStartMinutes` / `learnedNightEndMinutes` (int, last calculation)
- `suppressNightFeedingReminders` (bool, default `true` — hide feeding banner + skip 3h feeding notification during in-progress sleep or the quiet window; medicine is not suppressed)
- `reminderSnoozeUntil` (ISO DateTime string, optional)
- `dismissedFeedingId` (string, optional)
- `dismissedWeightId` (string, optional)

## Models

**Feeding:** `id` String, `kind` FeedingKind `breast` | `bottle`, `side` BreastSide `left` | `right` | `both` | `none`, `durationSeconds` int, `quantityMl` int?, `at` DateTime, `notes` String.

**SleepSession:** `id`, `start` DateTime, `end` DateTime? (null = in progress), `quality` int? 1–5, `notes` String.

Only one in-progress sleep at a time. Duration: if `end == null` use `DateTime.now() - start`.

**Diaper:** `id`, `kind` DiaperKind `wet` | `dirty` | `both`, `at` DateTime.

**WeightEntry:** `id`, `kg` double, `subject` WeightSubject `baby` | `mother`, `date` DateTime (date-only local midnight).

**WaterEntry:** `id`, `ml` int, `at` DateTime. Do **not** add a subject flag (that would change the adapter). Mother water is `MotherWater`.

**Note:** `id` String, `text` String, `date` DateTime (local midnight), `at` DateTime, `linkedEntryId` String?, `linkedKind` NoteLinkKind `none` | `feeding` | `sleep`.

**Symptom:** `id` String, `kind` SymptomKind `fever` | `colic` | `other`, `temperatureC` double?, `notes` String, `at` DateTime.

**Medication:** `id` String, `name` String, `dose` double, `unit` DoseUnit `ml` | `mg` | `drops`, `reason` String, `at` DateTime, `nextDoseAt` DateTime?, `notes` String.

**Milestone:** `id` String, `title` String, `at` DateTime, `notes` String, `photoPath` String?, `category` MilestoneCategory `motor` | `social` | `language` | `other`.

**Vaccine:** `id` String, `name` String, `scheduledDate` DateTime (date-only local midnight), `givenDate` DateTime?, `notes` String, `reminderOn` bool.

**Appointment:** `id` String, `title` String, `at` DateTime, `place` String, `notes` String, `reminderOn` bool.

**HeightEntry:** `id` String, `cm` double, `date` DateTime (date-only local midnight).

**MotherMeal:** `id` String, `at` DateTime, `description` String, `kcal` int?, `mealType` MealType `breakfast` | `lunch` | `dinner` | `snack`.

**MotherWater:** `id` String, `ml` int, `at` DateTime.

**TimelineEntry** is a sealed Dart type (not persisted) wrapping Feeding, SleepSession, Diaper, WeightEntry, WaterEntry, Symptom, or Medication with `DateTime at`. History timeline includes symptoms and medications.

**DailyMetric:** `day` DateTime, `value` double.

**PeriodStats:** `period` StatsPeriod, `rangeStart` DateTime, `rangeEnd` DateTime, `feedingCount` int, `sleepTotal` Duration, `diaperCount` int, `waterMl` int, `avgSleepDuration` Duration, `avgFeedingInterval` Duration, `medianFeedingInterval` Duration, `babyGainGPerDay` double?, `babyGainGPerWeek` double?, `babyTrend` WeightTrend, `motherDeltaKg` double?, `sleepHoursByDay` `List<DailyMetric>`, `feedingCountByDay` `List<DailyMetric>`.

**NextEventPrediction:** `estimatedAt` DateTime?, `typicalInterval` Duration, `fromNow` Duration?, `sampleSize` int, `confidence` PredictionConfidence `none` | `low` | `high`, optional `nextCycleAt` DateTime? (first future `last + n*interval` when `estimatedAt` is already past).

**AppReminder:** `id` String, `kind` ReminderKind `feedingDue` | `weighBaby` | `medicationDue`, titleKey or message, `at` DateTime?.

Enums:

- `StatsPeriod { day, week, month }` — today | last 7 local days | last 30 local days
- `WeightTrend { rising, falling, stable, unknown }`
- `NoteLinkKind { none, feeding, sleep }`
- `PredictionConfidence { none, low, high }`
- `SymptomKind { fever, colic, other }`
- `DoseUnit { ml, mg, drops }`
- `ReminderKind { feedingDue, weighBaby, medicationDue }`
- `BabySex { unspecified, male, female }`
- `MilestoneCategory { motor, social, language, other }`
- `MealType { breakfast, lunch, dinner, snack }`

## Routes

| Path           | Screen                  |
|----------------|-------------------------|
| `/`            | HomeScreen              |
| `/feeding`     | FeedingFormScreen       |
| `/sleep`       | SleepFormScreen         |
| `/diaper`      | DiaperFormScreen        |
| `/weight`      | WeightFormScreen        |
| `/water`       | WaterFormScreen         |
| `/history`     | DailyHistoryScreen      |
| `/stats`       | StatsScreen             |
| `/notes`       | NotesListScreen         |
| `/notes/new`   | NoteFormScreen          |
| `/health`      | HealthListScreen        |
| `/symptom`     | SymptomFormScreen       |
| `/medication`  | MedicationFormScreen    |
| `/settings`      | ReminderSettingsScreen     |
| `/baby`          | BabyProfileScreen          |
| `/growth`        | GrowthScreen               |
| `/milestones`    | MilestonesListScreen       |
| `/milestone`     | MilestoneFormScreen        |
| `/care`          | CareListScreen             |
| `/vaccine`       | VaccineFormScreen          |
| `/appointment`   | AppointmentFormScreen      |
| `/mother`        | MotherScreen               |
| `/mother-meal`   | MotherMealFormScreen       |
| `/mother-water`  | MotherWaterFormScreen      |
| `/height`        | HeightFormScreen           |

Integrator adds `StatefulShellRoute` tabs: Home / History / Stats / Notes. Do **not** add a fifth bottom-nav tab. Health is a Home button plus pushed `/health`. Growth, milestones, care, and mother are Home secondary buttons plus pushed routes. Forms stay pushed routes.

## Edit existing entries

Create routes (`/feeding`, `/sleep`, `/diaper`, `/weight`, `/water`, `/symptom`, `/medication`, `/milestone`, `/vaccine`, `/appointment`, `/mother-meal`, `/mother-water`, `/height`) accept an optional query `id`. When present, the form loads that Hive entry and save calls the matching list notifier `update` with the **same** `id` (do not mint a new id).

- `Feeding.at`, `Diaper.at`, `WaterEntry.at`, `SleepSession.start` / `end`, `WeightEntry.date`, `Symptom.at`, and `Medication.at` / `nextDoseAt` are editable via `copyWith` and persist through TypeAdapters.
- Sleep duration is derived: `(end ?? DateTime.now()) - start`. `copyWith(end: null)` clears `end` (in progress).
- Weight `date` and `HeightEntry.date` / `Vaccine.scheduledDate` are date-only local midnight; there is no persisted time field on those dates.
- `Milestone.at`, `Appointment.at`, `MotherMeal.at`, `MotherWater.at`, `Vaccine.givenDate`, `Milestone.photoPath`, and `MotherMeal.kcal` are editable via `copyWith`.

v0.1, v0.2, v0.3, and v0.4 public APIs below remain required. v0.5 APIs are additive.

## Required public APIs (v0.1, still required)

- `class HiveService { static Future<void> init(); static Future<void> initForTest(String path); }`
- `feedingListProvider` → `List<Feeding>` with notifier methods `add` / `update` / `remove`
- `sleepListProvider`, `diaperListProvider`, `weightListProvider`, `waterListProvider` similarly
- `dailySummaryProvider` → `DailySummary { feedingCount, sleep Duration, diaperCount, waterMl, latestBabyKg double? }`
- `statsProvider` → `StatsSnapshot` (daily totals, avgSleep, avgFeedingInterval, babyGainGPerDay, lastIntervalGainGPerDay)
- `themeSettingsProvider` → `ThemeSettings { ThemeMode mode, bool nightMode }` with `setMode`, `setNightMode`
- `class StatsCalculator` with static `averageSleepDuration`, `averageFeedingInterval`, `babyWeightGainGramsPerDay`, `lastIntervalGainGramsPerDay`
- `AppTheme.light`, `AppTheme.dark`, `NightTheme.data` (all `ThemeData`)
- `class LargeActionButton`, `class DailySummaryCard`

Weight gain: sort baby weights by date; if >= 2 and days > 0: `(last.kg - first.kg) * 1000 / days`. Same-day span → null.

## Required public APIs (v0.2, still required)

- `noteListProvider` → `List<Note>` with notifier methods `add` / `update` / `remove`
- `enum StatsPeriod { day, week, month }`
- `enum WeightTrend { rising, falling, stable, unknown }`
- `class DailyMetric { DateTime day, double value }`
- `class PeriodStats` (see Models)
- `statsPeriodProvider` (`Notifier`, default `StatsPeriod.week`) + `periodStatsProvider` → `PeriodStats`
- `class StatsCalculator` additional statics: `medianFeedingInterval`, `babyWeightGainGramsPerWeek`, `babyWeightTrend`, `motherWeightDeltaKg`, `sleepHoursByDay`, `feedingCountByDay`
- `class Predictor { static nextFeeding, nextSleep }` using median of last 8 intervals; drop feeding gaps `> 8h`
- `class NextEventPrediction` (see Models)
- `predictionProvider`
- `class PredictionCard`, `class EmptyState`
- chart widgets under `lib/widgets/charts/`

Weight trend: last-interval g/day vs overall; `|delta| < 5` ⇒ `stable`. `g/week = g/day * 7`.

Confidence: `< 3` samples ⇒ `none`; IQR/median `> 0.4` ⇒ `low` (roughly); else `high` (usually).

Keep existing `Predictor.nextFeeding` / `nextSleep` math unless a test requires a tiny fix.

Predictor: typical interval is the median of the last 8 kept gaps; feeding drops gaps `> 8h` and falls back to the average of remaining positive gaps when every gap is dropped. `estimatedAt = last + interval` and stays in the past when that instant is already past (`fromNow` vs local `DateTime.now()`). Do not roll interval-based estimates forward.

v0.3 PredictionCard: when `confidence != none` and the estimate is still in the future, show next-feeding/sleep title, `inAbout` (Daqui a Xh Ym), and `aroundTime` (Por volta das HH:mm). When `estimatedAt` is already past, that is **overdue**, not “next”: overdue title, `overdueAbout` (Atrasada cerca de Xm), `expectedAtTime` (Prevista para as HH:mm), and optional `nextCycleAround` if `nextCycleAt` is in the future. Never show `aroundTime` on a past clock.

History (`DailyHistoryScreen`) is **any selected local day** (default today; previous/next chevrons and a date-picker tap). Filter is half-open `[startOfLocalDay, endOfDay)` after `toLocal()`, including symptoms and medications. Edit routes still work. Empty days keep `DailySummaryCard` zeros for that day (title Hoje or the formatted date) and `emptyRecordsThisDay`.

## Required public APIs (v0.3)

- `symptomListProvider` → `List<Symptom>` with notifier methods `add` / `update` / `remove`
- `medicationListProvider` → `List<Medication>` with notifier methods `add` / `update` / `remove`
- `class ReminderEngine { static List<AppReminder> evaluate(...); }`
- `reminderListProvider` → `List<AppReminder>`
- `class NotificationService`
- `class AppReminder` (see Models)

## Required public APIs (v0.4)

- `milestoneListProvider` → `List<Milestone>` with notifier methods `add` / `update` / `remove`
- `vaccineListProvider` → `List<Vaccine>` with notifier methods `add` / `update` / `remove`
- `appointmentListProvider` → `List<Appointment>` with notifier methods `add` / `update` / `remove`
- `heightListProvider` → `List<HeightEntry>` with notifier methods `add` / `update` / `remove`
- `motherMealListProvider` → `List<MotherMeal>` with notifier methods `add` / `update` / `remove`
- `motherWaterListProvider` → `List<MotherWater>` with notifier methods `add` / `update` / `remove`
- `enum MilestoneCategory { motor, social, language, other }`
- `enum MealType { breakfast, lunch, dinner, snack }`
- `class HeightPercentiles` (or equivalent) — small embedded WHO-style table by sex + age in months; lookup is approximate, **not medical advice**

Keep `BabyProfile` typeId 8, `BabyAge`, `AgeBands`, blended `Predictor`, overdue copy, `/baby`, `BabyAgeCard`.

## Reminders and local notifications

`ReminderEngine.evaluate(...)` returns on-screen `AppReminder`s (`feedingDue`, `weighBaby`, `medicationDue`).

Dismiss / snooze:

- Snooze all on-screen reminders until `now + 30 min` via `reminderSnoozeUntil`.
- Dismiss hides until the underlying event changes (store `dismissedFeedingId` / `dismissedWeightId` in settings).

OS local notifications (no FCM):

- Feeding interval, if `feedingReminderEnabled` and `notificationsEnabled`.
- Medication `nextDoseAt`, if `notificationsEnabled`.
- Quiet hours are learned from baby `SleepSession` rows (local timezone, duration ≥ 4h or start hour ≥ 20, median start − 30 min / median end). Fallback 00:30–08:00 until 5 nights. Only the 3h feeding reminder is suppressed; medication still fires. In-progress baby sleep is also quiet. Manual mode uses two time pickers.

## Baby profile (local)

Hive `BabyProfile` typeId **8**, box `baby_profiles`, single key `current`.

Fields: `id` String, `name` String (optional empty), `birthDate` DateTime (required), `sex` `unspecified` | `male` | `female`, `dueDate` DateTime?, `gestationalWeeks` int?.

Runtime `BabyAge`: chronological days/weeks/months; corrected age when preterm (`gestationalWeeks < 37` or born ≥14 days before `dueDate`). Age-band lookup uses corrected days when preterm.

Age-band table (`AgeBands`, approximate, **not medical advice**): typical feeding interval, wake interval, and daily sleep hours by age.

`Predictor.nextFeeding` / `nextSleep` blend this baby's recent median interval with the age-band default (`sampleSize / 6`, capped at 85% baby). Few samples lean on the band; many lean on this baby. One feeding plus a band is enough for a clock estimate. A past `estimatedAt` is still overdue, never labelled “next”.

Home shows age (e.g. “2 months and 4 days” / “2 meses e 4 dias”) and, when useful, “this baby's pattern” plus “typical range for this age”. Stats warns if birth date is missing (growth/percentiles). Route `/baby` create/edit. No cloud, no family sharing.

## Theme / night mode

Night mode overrides light/dark with `NightTheme.data` and large tap targets (min 64, home buttons 88). Keep near-black surfaces.

Add `NoSplash`, fade transitions, optional colors on `LargeActionButton`. Feeding amber, Sleep blue, Diaper teal (applied on Home by integrator). Keep Feeding/Sleep/Diaper Home colors. Keep the Feeding Home label (`feeding`) so `widget_test` passes.

## v0.4 — growth, milestones, care, mother

Keep the v0.3 baby profile: Hive `BabyProfile` typeId **8**, box `baby_profiles`, `BabyAge`, `AgeBands`, blended `Predictor`, overdue copy, route `/baby`, `BabyAgeCard`. Birth date is required for age and for height percentiles.

New Hive types (append-only typeIds **9–14**):

| Type         | typeId | Box             |
|--------------|--------|-----------------|
| Milestone    | 9      | `milestones`    |
| Vaccine      | 10     | `vaccines`      |
| Appointment  | 11     | `appointments`  |
| HeightEntry  | 12     | `heights`       |
| MotherMeal   | 13     | `mother_meals`  |
| MotherWater  | 14     | `mother_waters` |

**Milestones.** Title, `at`, notes, optional on-device photo (`photoPath`), category motor / social / language / other. Camera and gallery via `image_picker`; copy into an app directory from `path_provider`. No cloud. Suggested titles: first smile, sat up, crawled, walked, first word.

**Vaccines and appointments (care).** Vaccines: name, `scheduledDate` (local midnight), optional `givenDate`, notes, `reminderOn`. Appointments: title, `at`, place, notes, `reminderOn`. Local notifications when `reminderOn` and `notificationsEnabled`. Mark vaccine as given by setting `givenDate`.

**Height and percentiles.** `HeightEntry.cm` + `date` (local midnight). Growth screen shows height (and existing baby weights as needed) plus a small embedded WHO-style percentile table by sex and age in months. Document as approximate, **not medical advice** (`notMedicalAdvice`). Needs birth date (`defineBirthDate` / existing `growthNeedsBirthDate`).

**Mother meals and water.** `MotherMeal` (description, optional kcal, meal type breakfast / lunch / dinner / snack) and `MotherWater` (`ml`, `at`). Separate from baby `WaterEntry`. Today’s mother log is meals + water, not a subject flag on water.

**Home (still 4 tabs).** `BabyAgeCard`, then at most two compact cards (latest milestone, next care item — soonest upcoming vaccine `scheduledDate` or appointment `at`). Keep existing large Feeding / Sleep / Diaper / Weight / Water actions. Secondary buttons like Health: Perfil (`profile` → `/baby`), Crescimento (`growth` → `/growth`), Marcos (`milestones` → `/milestones`), Vacinas/Consultas (`vaccinesAndAppointments` → `/care`), Mãe (`mother` → `/mother`).

**Pushed routes.** `/growth`, `/milestones`, `/milestone`, `/care`, `/vaccine`, `/appointment`, `/mother`, `/mother-meal`, `/mother-water`, `/height`. Forms take query `id` for edit.

Night: min taps 64, home buttons 88.

Existing v0.4 Hive types that must not change (already in boxes): `MotherWalk` typeId **15** box `mother_walks`; `MotherSleep` typeId **16** box `mother_sleeps`. Do **not** change typeIds 0–16 or existing TypeAdapter field order.

## v0.5 — auth, one family, Hive-first sync

v0.5 **extends** v0.4. Do not rebuild v0.1–v0.4. Unsigned-in stays the current local-only behaviour: one family / one baby on this device. UI reads and writes Hive only. A `SyncService` pushes/pulls when the user is signed in **and** online.

**Backend.** Supabase Auth (email/password, not magic link) + Postgres + Realtime. No Firebase. One backend only.

**Config.** `lib/config/supabase_env.dart` reads `--dart-define=SUPABASE_URL` and `--dart-define=SUPABASE_ANON_KEY`, with gitignored `lib/config/supabase_local.dart` as fallback. Never hardcode keys in widgets. Never the service_role key.

**Hive sync metadata (append-only).** Do **not** add `updatedAt`/`createdBy` fields to existing adapters (that corrupts boxes). Sync metadata is a **new** Hive type:

| Type        | typeId | Box           |
|-------------|--------|---------------|
| SyncMeta    | 17     | `record_sync` |
| FamilyCache | 18     | `families`    |
| SleepCue    | 20     | `sleep_cues`  |

**SyncMeta** typeId **17**, box `record_sync`: `id` (same as record id), `collection` String, `updatedAt` DateTime, `createdById` String, `createdByName` String, `deleted` bool, `dirty` bool.

**FamilyCache** typeId **18** (optional), box `families`: `id`, `name`, `inviteCode`, `ownerUserId`, `babyProfileId`.

**SleepCue** typeId **20**, box `sleep_cues` (Hive only, not synced, no notifications): `id`, `dateTime`, `cues` (`yawn`, `eye_rub`, `stare`, `fuss`, `arch`, `late_cry`), `followedBy` (`sleep` | `feeding` | `nothing`), `notes`. Not medical advice.

Keep typeIds 0–16 and all existing boxes. Hand-written Hive TypeAdapters.

**Remote tables** (see SETUP.md): `families`, `family_members`, `records` (`family_id`, `collection`, `record_id`, `updated_at`, `created_by`, `payload` jsonb, `deleted`). Last write wins on `updated_at`. Never duplicate `record_id`+`collection`.

**Sync collections:** `feeding`, `sleep`, `diaper`, `weight`, `height`, `water`, `notes`, `symptom`, `medication`, `milestone`, `vaccine`, `appointment`, `mother_meal`, `mother_water`, `mother_walk`, `mother_sleep`, `baby_profile`.

**MotherWalk:** sync the saved record (totals + sampled points). Do **not** live-stream GPS to other users.

**Auth and family.** Email/password sign-in and sign-up. One family per unsigned-in local store; signed-in users create or join **one** family via invite code. Skip multiple babies. Skip remote push notifications (local reminders stay).

**Routes** (pushed, not new tabs; still four bottom-nav tabs):

| Path           | Screen        |
|----------------|---------------|
| `/welcome`     | Welcome       |
| `/sign-in`     | Sign in       |
| `/sign-up`     | Sign up       |
| `/account`     | Account       |
| `/family`      | Family        |
| `/family-join` | Join family   |

**Home.** Small sync chip: `syncSynced` (Sincronizado) / `syncSyncing` (A sincronizar...) / `syncOffline` (Sem rede (local)). Night min taps 64. Keep the Feeding Home label (`feeding`) so `widget_test` passes.

**Out of scope (v0.5).** Multiple babies, Fourier, public profiles, live GPS sharing of walks, smart home, FCM unless trivial, hive_generator, build_runner, riverpod_generator. Do not rebuild v0.1–v0.4.
