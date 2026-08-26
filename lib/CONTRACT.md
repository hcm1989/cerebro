# Cerebro v0.2 contract

Package name: `cerebro`. App title: **Cerebro**.

v0.2 **extends** v0.1. Do not replace or rebuild v0.1 models, forms, Home, or Hive boxes. Every v0.1 API below remains required.

## Stack

Flutter, hive + hive_flutter, flutter_riverpod, go_router, fl_chart, intl, uuid, Material 3.

If hive / hive_flutter fail to resolve on SDK 3.13, use hive_ce + hive_ce_flutter (same TypeAdapter API).

Do **not** use hive_generator, build_runner, or riverpod_generator. Hand-written Hive TypeAdapters and plain flutter_riverpod (`Notifier` / `NotifierProvider` / `Provider`).

Do **not** add new pubspec dependencies.

UI language: English and European Portuguese (`en`, `pt` / `pt_PT`). Integrator owns arb files if you are a feature agent.

Comments: short and factual. Prefer clarity over cleverness.

## Out of scope

Login, Firebase, cloud sync, user sharing, notifications, Fourier analysis, ML libraries.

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

Boxes: `feedings`, `sleeps`, `diapers`, `weights`, `waters`, `notes`, `settings`.

Settings box keys (unchanged):

- `themeMode` (string: `system` | `light` | `dark`)
- `nightMode` (bool)
- `locale`

## Models

**Feeding:** `id` String, `kind` FeedingKind `breast` | `bottle`, `side` BreastSide `left` | `right` | `both` | `none`, `durationSeconds` int, `quantityMl` int?, `at` DateTime, `notes` String.

**SleepSession:** `id`, `start` DateTime, `end` DateTime? (null = in progress), `quality` int? 1–5, `notes` String.

Only one in-progress sleep at a time. Duration: if `end == null` use `DateTime.now() - start`.

**Diaper:** `id`, `kind` DiaperKind `wet` | `dirty` | `both`, `at` DateTime.

**WeightEntry:** `id`, `kg` double, `subject` WeightSubject `baby` | `mother`, `date` DateTime (date-only local midnight).

**WaterEntry:** `id`, `ml` int, `at` DateTime.

**Note:** `id` String, `text` String, `date` DateTime (local midnight), `at` DateTime, `linkedEntryId` String?, `linkedKind` NoteLinkKind `none` | `feeding` | `sleep`.

**TimelineEntry** is a sealed Dart type (not persisted) wrapping one of the five v0.1 entries with `DateTime at`.

**DailyMetric:** `day` DateTime, `value` double.

**PeriodStats:** `period` StatsPeriod, `rangeStart` DateTime, `rangeEnd` DateTime, `feedingCount` int, `sleepTotal` Duration, `diaperCount` int, `waterMl` int, `avgSleepDuration` Duration, `avgFeedingInterval` Duration, `medianFeedingInterval` Duration, `babyGainGPerDay` double?, `babyGainGPerWeek` double?, `babyTrend` WeightTrend, `motherDeltaKg` double?, `sleepHoursByDay` `List<DailyMetric>`, `feedingCountByDay` `List<DailyMetric>`.

**NextEventPrediction:** `estimatedAt` DateTime?, `typicalInterval` Duration, `fromNow` Duration?, `sampleSize` int, `confidence` PredictionConfidence `none` | `low` | `high`.

Enums:

- `StatsPeriod { day, week, month }` — today | last 7 local days | last 30 local days
- `WeightTrend { rising, falling, stable, unknown }`
- `NoteLinkKind { none, feeding, sleep }`
- `PredictionConfidence { none, low, high }`

## Routes

| Path         | Screen             |
|--------------|--------------------|
| `/`          | HomeScreen         |
| `/feeding`   | FeedingFormScreen  |
| `/sleep`     | SleepFormScreen    |
| `/diaper`    | DiaperFormScreen   |
| `/weight`    | WeightFormScreen   |
| `/water`     | WaterFormScreen    |
| `/history`   | DailyHistoryScreen |
| `/stats`     | StatsScreen        |
| `/notes`     | NotesListScreen    |
| `/notes/new` | NoteFormScreen     |

Integrator adds `StatefulShellRoute` tabs: Home / History / Stats / Notes. Forms stay pushed routes.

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

## Required public APIs (v0.2)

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

## Theme / night mode

Night mode overrides light/dark with `NightTheme.data` and large tap targets (min 64, home buttons 88). Keep near-black surfaces.

Add `NoSplash`, fade transitions, optional colors on `LargeActionButton`. Feeding amber, Sleep blue, Diaper teal (applied on Home by integrator).
