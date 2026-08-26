import 'daily_summary.dart';
import 'period_stats.dart';

class StatsSnapshot {
  const StatsSnapshot({
    this.dailyTotals = const <DateTime, DailySummary>{},
    this.avgSleep = Duration.zero,
    this.avgFeedingInterval = Duration.zero,
    this.babyGainGPerDay,
    this.lastIntervalGainGPerDay,
    this.babyGainGPerWeek,
    this.babyTrend = WeightTrend.unknown,
  });

  final Map<DateTime, DailySummary> dailyTotals;
  final Duration avgSleep;
  final Duration avgFeedingInterval;
  final double? babyGainGPerDay;
  final double? lastIntervalGainGPerDay;
  final double? babyGainGPerWeek;
  final WeightTrend babyTrend;
}
