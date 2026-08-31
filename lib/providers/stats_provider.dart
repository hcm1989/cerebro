import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_summary.dart';
import '../models/period_stats.dart';
import '../models/stats_snapshot.dart';
import '../models/weight_entry.dart';
import '../utils/date_utils.dart';
import '../utils/stats_calculator.dart';
import 'daily_summary_provider.dart';
import 'diaper_provider.dart';
import 'feeding_provider.dart';
import 'mother_sleep_provider.dart';
import 'sleep_provider.dart';
import 'water_provider.dart';
import 'weight_provider.dart';

final statsProvider = Provider<StatsSnapshot>((ref) {
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  final diapers = ref.watch(diaperListProvider);
  final weights = ref.watch(weightListProvider);
  final waters = ref.watch(waterListProvider);

  final now = DateTime.now();
  final today = startOfLocalDay(now);

  final dailyTotals = <DateTime, DailySummary>{};
  for (var i = 6; i >= 0; i--) {
    final day = today.subtract(Duration(days: i));
    dailyTotals[day] = summarizeDay(
      day: day,
      feedings: feedings,
      sleeps: sleeps,
      diapers: diapers,
      weights: weights,
      waters: waters,
    );
  }

  final completedSleeps = lastNDays(
    sleeps.where((s) => s.end != null),
    (s) => s.start,
    n: 7,
    now: now,
  );
  final recentFeedings = lastNDays(feedings, (f) => f.at, n: 7, now: now);

  return StatsSnapshot(
    dailyTotals: dailyTotals,
    avgSleep: StatsCalculator.averageSleepDuration(completedSleeps),
    avgFeedingInterval: StatsCalculator.averageFeedingInterval(recentFeedings),
    babyGainGPerDay: StatsCalculator.babyWeightGainGramsPerDay(weights),
    lastIntervalGainGPerDay: StatsCalculator.lastIntervalGainGramsPerDay(
      weights,
    ),
    babyGainGPerWeek: StatsCalculator.babyWeightGainGramsPerWeek(weights),
    babyTrend: StatsCalculator.babyWeightTrend(weights),
  );
});

class StatsPeriodNotifier extends Notifier<StatsPeriod> {
  @override
  StatsPeriod build() => StatsPeriod.week;

  void setPeriod(StatsPeriod period) {
    state = period;
  }
}

final statsPeriodProvider =
    NotifierProvider<StatsPeriodNotifier, StatsPeriod>(StatsPeriodNotifier.new);

final periodStatsProvider = Provider<PeriodStats>((ref) {
  final period = ref.watch(statsPeriodProvider);
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  final diapers = ref.watch(diaperListProvider);
  final weights = ref.watch(weightListProvider);
  final waters = ref.watch(waterListProvider);
  final motherSleeps = ref.watch(motherSleepListProvider);

  final now = DateTime.now();
  final n = switch (period) {
    StatsPeriod.day => 1,
    StatsPeriod.week => 7,
    StatsPeriod.month => 30,
  };
  final rangeEnd = startOfLocalDay(now);
  final rangeStart = rangeEnd.subtract(Duration(days: n - 1));

  var feedingCount = 0;
  var sleepTotal = Duration.zero;
  var diaperCount = 0;
  var waterMl = 0;
  var motherSleepTotal = Duration.zero;
  for (var i = 0; i < n; i++) {
    final day = rangeStart.add(Duration(days: i));
    final summary = summarizeDay(
      day: day,
      feedings: feedings,
      sleeps: sleeps,
      diapers: diapers,
      weights: weights,
      waters: waters,
    );
    feedingCount += summary.feedingCount;
    sleepTotal += summary.sleep;
    diaperCount += summary.diaperCount;
    waterMl += summary.waterMl;
    motherSleepTotal += motherSleepTotalOnLocalDay(motherSleeps, day);
  }

  final completedSleeps = lastNDays(
    sleeps.where((s) => s.end != null),
    (s) => s.start,
    n: n,
    now: now,
  );
  final completedMotherSleeps = lastNDays(
    motherSleeps.where((s) => s.endAt != null),
    (s) => s.startAt,
    n: n,
    now: now,
  );
  final rangeFeedings = lastNDays(feedings, (f) => f.at, n: n, now: now);
  final rangeWeights = lastNDays(weights, (w) => w.date, n: n, now: now);
  final babyInRange = [
    for (final entry in rangeWeights)
      if (entry.subject == WeightSubject.baby) entry,
  ];
  final babySource = babyInRange.length < 2 ? weights : rangeWeights;

  return PeriodStats(
    period: period,
    rangeStart: rangeStart,
    rangeEnd: rangeEnd,
    feedingCount: feedingCount,
    sleepTotal: sleepTotal,
    diaperCount: diaperCount,
    waterMl: waterMl,
    avgSleepDuration: StatsCalculator.averageSleepDuration(completedSleeps),
    avgFeedingInterval: StatsCalculator.averageFeedingInterval(rangeFeedings),
    medianFeedingInterval: StatsCalculator.medianFeedingInterval(rangeFeedings),
    babyGainGPerDay: StatsCalculator.babyWeightGainGramsPerDay(babySource),
    babyGainGPerWeek: StatsCalculator.babyWeightGainGramsPerWeek(babySource),
    babyTrend: StatsCalculator.babyWeightTrend(babySource),
    motherDeltaKg: StatsCalculator.motherWeightDeltaKg(rangeWeights),
    sleepHoursByDay: StatsCalculator.sleepHoursByDay(
      sleeps,
      days: n,
      now: now,
    ),
    feedingCountByDay: StatsCalculator.feedingCountByDay(
      feedings,
      days: n,
      now: now,
    ),
    motherSleepTotal: motherSleepTotal,
    avgMotherSleepDuration: StatsCalculator.averageMotherSleepDuration(
      completedMotherSleeps,
    ),
    motherSleepHoursByDay: StatsCalculator.motherSleepHoursByDay(
      motherSleeps,
      days: n,
      now: now,
    ),
  );
});
