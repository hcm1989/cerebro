# Cerebro v0.3 contract

Package name: `cerebro`. App title: **Cerebro**.

v0.3 **extends** v0.2 (which extends v0.1). Do not replace or rebuild v0.1/v0.2 models, forms, Home, Stats, Notes, or Hive boxes. Every v0.1 and v0.2 API below remains required.

## Stack

Flutter, hive + hive_flutter, flutter_riverpod, go_router, fl_chart, intl, uuid, Material 3, flutter_local_notifications, timezone, flutter_timezone.

If hive / hive_flutter fail to resolve on SDK 3.13, use hive_ce + hive_ce_flutter (same TypeAdapter API).

Do **not** use hive_generator, build_runner, or riverpod_generator. Hand-written Hive TypeAdapters and plain flutter_riverpod (`Notifier` / `NotifierProvider` / `Provider`).

Required **new** pubspec dependencies (local notifications only):

- `flutter_local_notifications`
- `timezone`
- `flutter_timezone`

Do **not** add unrelated pubspec dependencies.

UI language: English and European Portuguese (`en`, `pt` / `pt_PT`). Integrator owns arb files if you are a feature agent.

Comments: short and factual. Prefer clarity over cleverness.

## Out of scope

Login, Firebase, FCM, cloud sync, family sharing, Fourier analysis, ML libraries, PDF, milestones, vaccines.

Remote / push notifications are out of scope. **Local** notifications (feeding interval and medication `nextDoseAt`) are in scope.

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

Boxes: `feedings`, `sleeps`, `diapers`, `weights`, `waters`, `notes`, `settings`, `symptoms`, `medications`.

Settings box keys (string / bool / int / double):

- `themeMode` (string: `system` | `light` | `dark`)
- `nightMode` (bool)
- `locale`
- `feedingReminderEnabled` (bool, default `true` — on-screen only until notifications are enabled)
- `feedingReminderHours` (double, default `3`)
- `weighReminderEnabled` (bool, default `true`)
- `weighReminderDays` (int, default `7`)
- `notificationsEnabled` (bool, default `false` until the user enables)
- `quietHoursStart` (int, default `22`)
- `quietHoursEnd` (int, default `7`)
- `reminderSnoozeUntil` (ISO DateTime string, optional)
- `dismissedFeedingId` (string, optional)
- `dismissedWeightId` (string, optional)

## Models

**Feeding:** `id` String, `kind` FeedingKind `breast` | `bottle`, `side` BreastSide `left` | `right` | `both` | `none`, `durationSeconds` int, `quantityMl` int?, `at` DateTime, `notes` String.

**SleepSession:** `id`, `start` DateTime, `end` DateTime? (null = in progress), `quality` int? 1–5, `notes` String.

Only one in-progress sleep at a time. Duration: if `end == null` use `DateTime.now() - start`.

**Diaper:** `id`, `kind` DiaperKind `wet` | `dirty` | `both`, `at` DateTime.

**WeightEntry:** `id`, `kg` double, `subject` WeightSubject `baby` | `mother`, `date` DateTime (date-only local midnight).

**WaterEntry:** `id`, `ml` int, `at` DateTime.

**Note:** `id` String, `text` String, `date` DateTime (local midnight), `at` DateTime, `linkedEntryId` String?, `linkedKind` NoteLinkKind `none` | `feeding` | `sleep`.

**Symptom:** `id` String, `kind` SymptomKind `fever` | `colic` | `other`, `temperatureC` double?, `notes` String, `at` DateTime.

**Medication:** `id` String, `name` String, `dose` double, `unit` DoseUnit `ml` | `mg` | `drops`, `reason` String, `at` DateTime, `nextDoseAt` DateTime?, `notes` String.

**TimelineEntry** is a sealed Dart type (not persisted) wrapping Feeding, SleepSession, Diaper, WeightEntry, WaterEntry, Symptom, or Medication with `DateTime at`. History timeline includes symptoms and medications.

**DailyMetric:** `day` DateTime, `value` double.

**PeriodStats:** `period` StatsPeriod, `rangeStart` DateTime, `rangeEnd` DateTime, `feedingCount` int, `sleepTotal` Duration, `diaperCount` int, `waterMl` int, `avgSleepDuration` Duration, `avgFeedingInterval` Duration, `medianFeedingInterval` Duration, `babyGainGPerDay` double?, `babyGainGPerWeek` double?, `babyTrend` WeightTrend, `motherDeltaKg` double?, `sleepHoursByDay` `List<DailyMetric>`, `feedingCountByDay` `List<DailyMetric>`.

**NextEventPrediction:** `estimatedAt` DateTime?, `typicalInterval` Duration, `fromNow` Duration?, `sampleSize` int, `confidence` PredictionConfidence `none` | `low` | `high`.

**AppReminder:** `id` String, `kind` ReminderKind `feedingDue` | `weighBaby` | `medicationDue`, titleKey or message, `at` DateTime?.

Enums:

- `StatsPeriod { day, week, month }` — today | last 7 local days | last 30 local days
- `WeightTrend { rising, falling, stable, unknown }`
- `NoteLinkKind { none, feeding, sleep }`
- `PredictionConfidence { none, low, high }`
- `SymptomKind { fever, colic, other }`
- `DoseUnit { ml, mg, drops }`
- `ReminderKind { feedingDue, weighBaby, medicationDue }`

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
| `/settings`    | ReminderSettingsScreen  |

Integrator adds `StatefulShellRoute` tabs: Home / History / Stats / Notes. Do **not** add a fifth bottom-nav tab. Health is a Home button plus pushed `/health`. Forms stay pushed routes.

## Edit existing entries

Create routes (`/feeding`, `/sleep`, `/diaper`, `/weight`, `/water`, `/symptom`, `/medication`) accept an optional query `id`. When present, the form loads that Hive entry and save calls the matching list notifier `update` with the **same** `id` (do not mint a new id).

- `Feeding.at`, `Diaper.at`, `WaterEntry.at`, `SleepSession.start` / `end`, `WeightEntry.date`, `Symptom.at`, and `Medication.at` / `nextDoseAt` are editable via `copyWith` and persist through TypeAdapters.
- Sleep duration is derived: `(end ?? DateTime.now()) - start`. `copyWith(end: null)` clears `end` (in progress).
- Weight `date` is date-only local midnight; there is no persisted time field.

v0.1, v0.2, and v0.3 public APIs below remain required.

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

v0.3 PredictionCard: when `confidence != none`, also show a clock-time phrase (`aroundTime`, e.g. Around 14:30) plus the existing usually/roughly text.

## Required public APIs (v0.3)

- `symptomListProvider` → `List<Symptom>` with notifier methods `add` / `update` / `remove`
- `medicationListProvider` → `List<Medication>` with notifier methods `add` / `update` / `remove`
- `class ReminderEngine { static List<AppReminder> evaluate(...); }`
- `reminderListProvider` → `List<AppReminder>`
- `class NotificationService`
- `class AppReminder` (see Models)

## Reminders and local notifications

`ReminderEngine.evaluate(...)` returns on-screen `AppReminder`s (`feedingDue`, `weighBaby`, `medicationDue`).

Dismiss / snooze:

- Snooze all on-screen reminders until `now + 30 min` via `reminderSnoozeUntil`.
- Dismiss hides until the underlying event changes (store `dismissedFeedingId` / `dismissedWeightId` in settings).

OS local notifications (no FCM):

- Feeding interval, if `feedingReminderEnabled` and `notificationsEnabled`.
- Medication `nextDoseAt`, if `notificationsEnabled`.
- Quiet hours 22:00–07:00 skip feeding and weigh OS alerts; medication still fires.

## Theme / night mode

Night mode overrides light/dark with `NightTheme.data` and large tap targets (min 64, home buttons 88). Keep near-black surfaces.

Add `NoSplash`, fade transitions, optional colors on `LargeActionButton`. Feeding amber, Sleep blue, Diaper teal (applied on Home by integrator). Keep Feeding/Sleep/Diaper Home colors.
