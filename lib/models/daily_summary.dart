class DailySummary {
  const DailySummary({
    required this.feedingCount,
    required this.sleep,
    required this.diaperCount,
    required this.waterMl,
    this.latestBabyKg,
  });

  final int feedingCount;
  final Duration sleep;
  final int diaperCount;
  final int waterMl;
  final double? latestBabyKg;
}
