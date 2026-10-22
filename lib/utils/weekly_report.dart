import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/inventory_item.dart';
import '../models/sleep_session.dart';
import '../models/weight_entry.dart';
import 'date_utils.dart';
import 'sleep_day_split.dart';
import 'stats_calculator.dart';

const _sleepHighlight = Duration(minutes: 30);

class WeeklyReport {
  const WeeklyReport({
    required this.weekStart,
    required this.weekEnd,
    required this.sleepTotal,
    required this.sleepByDay,
    required this.feedingCount,
    required this.avgFeedsPerDay,
    required this.avgFeedingInterval,
    required this.wetCount,
    required this.dirtyCount,
    required this.bothCount,
    required this.wipesUsed,
    required this.lastWeightKg,
    required this.weightDeltaKg,
    required this.diapersRemaining,
    required this.wipesRemaining,
    required this.shortSleepWeekday,
    required this.mostFeedsWeekday,
    required this.mostFeedsCount,
  });

  /// Monday 00:00 local.
  final DateTime weekStart;

  /// Sunday 00:00 local (the last calendar day of the week).
  final DateTime weekEnd;
  final Duration sleepTotal;
  final List<Duration> sleepByDay;
  final int feedingCount;
  final double avgFeedsPerDay;
  final Duration? avgFeedingInterval;
  final int wetCount;
  final int dirtyCount;
  final int bothCount;
  final int wipesUsed;
  final double? lastWeightKg;
  final double? weightDeltaKg;
  final int? diapersRemaining;
  final int? wipesRemaining;
  final int? shortSleepWeekday;
  final int? mostFeedsWeekday;
  final int mostFeedsCount;

  int get diaperCount => wetCount + dirtyCount + bothCount;

  bool get isEmpty =>
      feedingCount == 0 &&
      sleepTotal <= Duration.zero &&
      diaperCount == 0 &&
      lastWeightKg == null;
}

WeeklyReport buildWeeklyReport({
  required DateTime weekStart,
  required Iterable<Feeding> feedings,
  required Iterable<SleepSession> sleeps,
  required Iterable<Diaper> diapers,
  required Iterable<WeightEntry> weights,
  Iterable<InventoryItem> inventory = const [],
  DateTime? now,
}) {
  final monday = startOfLocalWeek(weekStart);
  final sunday = addLocalDays(monday, 6);
  final nextMonday = addLocalDays(monday, 7);
  final clock = now ?? DateTime.now();
  final days = [for (var i = 0; i < 7; i++) addLocalDays(monday, i)];

  final sleepByDay = [
    for (final day in days) sleepTotalOnLocalDay(sleeps, day, now: clock),
  ];
  var sleepTotal = Duration.zero;
  for (final slice in sleepByDay) {
    sleepTotal += slice;
  }

  final weekFeedings = [
    for (final feeding in feedings)
      if (isInLocalWeek(feeding.at, monday)) feeding,
  ];
  Duration? avgGap;
  if (weekFeedings.length >= 2) {
    final gap = StatsCalculator.averageFeedingInterval(weekFeedings);
    if (gap > Duration.zero) avgGap = gap;
  }

  var wet = 0;
  var dirty = 0;
  var both = 0;
  var wipes = 0;
  for (final diaper in diapers) {
    if (!isInLocalWeek(diaper.at, monday)) continue;
    switch (diaper.kind) {
      case DiaperKind.wet:
        wet++;
      case DiaperKind.dirty:
        dirty++;
      case DiaperKind.both:
        both++;
    }
    wipes += diaper.wipesUsed < 0 ? 0 : diaper.wipesUsed;
  }

  final thisWeekWeights = _babyWeightsInRange(weights, monday, nextMonday);
  final previousWeights = _babyWeightsInRange(
    weights,
    addLocalDays(monday, -7),
    monday,
  );
  final lastKg = thisWeekWeights.isEmpty ? null : thisWeekWeights.last.kg;
  double? delta;
  if (lastKg != null && previousWeights.isNotEmpty) {
    delta = lastKg - previousWeights.last.kg;
  }

  int? diapersRemaining;
  int? wipesRemaining;
  for (final item in inventory) {
    if (item.kind == InventoryKind.diaper) diapersRemaining = item.quantity;
    if (item.kind == InventoryKind.wipes) wipesRemaining = item.quantity;
  }

  return WeeklyReport(
    weekStart: monday,
    weekEnd: sunday,
    sleepTotal: sleepTotal,
    sleepByDay: sleepByDay,
    feedingCount: weekFeedings.length,
    avgFeedsPerDay: weekFeedings.length / 7,
    avgFeedingInterval: avgGap,
    wetCount: wet,
    dirtyCount: dirty,
    bothCount: both,
    wipesUsed: wipes,
    lastWeightKg: lastKg,
    weightDeltaKg: delta,
    diapersRemaining: diapersRemaining,
    wipesRemaining: wipesRemaining,
    shortSleepWeekday: _shortestSleepWeekday(sleepByDay, days),
    mostFeedsWeekday: _mostFeedsWeekday(feedings, days),
    mostFeedsCount: _maxFeeds(feedings, days),
  );
}

List<WeightEntry> _babyWeightsInRange(
  Iterable<WeightEntry> weights,
  DateTime start,
  DateTime endExclusive,
) {
  final list = [
    for (final entry in weights)
      if (entry.subject == WeightSubject.baby)
        if (!entry.date.toLocal().isBefore(start) &&
            entry.date.toLocal().isBefore(endExclusive))
          entry,
  ]..sort((a, b) => a.date.compareTo(b.date));
  return list;
}

int? _shortestSleepWeekday(List<Duration> sleepByDay, List<DateTime> days) {
  Duration? min;
  Duration? max;
  var minIndex = -1;
  var counted = 0;
  for (var i = 0; i < sleepByDay.length; i++) {
    final value = sleepByDay[i];
    if (value <= Duration.zero) continue;
    counted++;
    if (min == null || value < min) {
      min = value;
      minIndex = i;
    }
    if (max == null || value > max) max = value;
  }
  if (counted < 2 || min == null || max == null || minIndex < 0) return null;
  if (max - min < _sleepHighlight) return null;
  return days[minIndex].weekday;
}

int _feedsOnDay(Iterable<Feeding> feedings, DateTime day) {
  var count = 0;
  for (final feeding in feedings) {
    if (isInLocalDayRange(feeding.at, day)) count++;
  }
  return count;
}

int _maxFeeds(Iterable<Feeding> feedings, List<DateTime> days) {
  var max = 0;
  for (final day in days) {
    final count = _feedsOnDay(feedings, day);
    if (count > max) max = count;
  }
  return max;
}

int? _mostFeedsWeekday(Iterable<Feeding> feedings, List<DateTime> days) {
  var max = 0;
  var maxIndex = -1;
  var ties = 0;
  for (var i = 0; i < days.length; i++) {
    final count = _feedsOnDay(feedings, days[i]);
    if (count > max) {
      max = count;
      maxIndex = i;
      ties = 1;
    } else if (count == max && count > 0) {
      ties++;
    }
  }
  if (max <= 0 || maxIndex < 0 || ties > 1) return null;
  return days[maxIndex].weekday;
}
