enum StatsPeriod { day, week, month }

enum WeightTrend { rising, falling, stable, unknown }

class DailyMetric {
  const DailyMetric({required this.day, required this.value});

  final DateTime day;
  final double value;
}

class PeriodStats {
  const PeriodStats({
    required this.period,
    required this.rangeStart,
    required this.rangeEnd,
    required this.feedingCount,
    required this.sleepTotal,
    required this.diaperCount,
    required this.waterMl,
    required this.avgSleepDuration,
    required this.avgFeedingInterval,
    required this.medianFeedingInterval,
    required this.babyTrend,
    required this.sleepHoursByDay,
    required this.feedingCountByDay,
    this.babyGainGPerDay,
    this.babyGainGPerWeek,
    this.motherDeltaKg,
    this.motherSleepTotal = Duration.zero,
    this.avgMotherSleepDuration = Duration.zero,
    this.motherSleepHoursByDay = const [],
  });

  final StatsPeriod period;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final int feedingCount;
  final Duration sleepTotal;
  final int diaperCount;
  final int waterMl;
  final Duration avgSleepDuration;
  final Duration avgFeedingInterval;
  final Duration medianFeedingInterval;
  final double? babyGainGPerDay;
  final double? babyGainGPerWeek;
  final WeightTrend babyTrend;
  final double? motherDeltaKg;
  final List<DailyMetric> sleepHoursByDay;
  final List<DailyMetric> feedingCountByDay;
  final Duration motherSleepTotal;
  final Duration avgMotherSleepDuration;
  final List<DailyMetric> motherSleepHoursByDay;
}
