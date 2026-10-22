class DailySummary {
  const DailySummary({
    required this.feedingCount,
    required this.sleep,
    required this.diaperCount,
    required this.waterMl,
    this.latestBabyKg,
    this.breastCount = 0,
    this.breastDurationSeconds = 0,
    this.bottleCount = 0,
    this.bottleMl = 0,
    this.solidCount = 0,
  });

  final int feedingCount;
  final Duration sleep;
  final int diaperCount;
  final int waterMl;
  final double? latestBabyKg;

  /// Breast feeds recorded that day. Zero when the day has no breast data.
  final int breastCount;

  /// Sum of recorded breast durations. Bottle duration is not included.
  final int breastDurationSeconds;

  /// Bottle feeds recorded that day. Zero when the day has no bottle data.
  final int bottleCount;

  /// Sum of recorded bottle millilitres. Unset amounts add nothing.
  final int bottleMl;

  /// Solid-food tastings recorded that day. Separate from breast and bottle.
  final int solidCount;

  int get breastMinutes =>
      breastDurationSeconds <= 0 ? 0 : breastDurationSeconds ~/ 60;

  bool get hasFeedingSplit => breastCount > 0 || bottleCount > 0;
}
