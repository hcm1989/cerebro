enum PredictionConfidence { none, low, high }

class NextEventPrediction {
  const NextEventPrediction({
    this.estimatedAt,
    this.typicalInterval = Duration.zero,
    this.fromNow,
    this.sampleSize = 0,
    this.confidence = PredictionConfidence.none,
    this.nextCycleAt,
    this.babyInterval,
    this.ageBandInterval,
    this.ageBandDailySleep,
    this.usedAgeBand = false,
  });

  final DateTime? estimatedAt;

  /// Interval used for the estimate (blended when an age-band is present).
  final Duration typicalInterval;
  final Duration? fromNow;
  final int sampleSize;
  final PredictionConfidence confidence;

  /// First future `last + n*interval` when [estimatedAt] is already past.
  final DateTime? nextCycleAt;

  /// This baby's recent median (or average fallback), if any.
  final Duration? babyInterval;

  /// Age-band default used in the blend, if any.
  final Duration? ageBandInterval;
  final Duration? ageBandDailySleep;
  final bool usedAgeBand;

  bool get hasEstimate =>
      confidence != PredictionConfidence.none || usedAgeBand;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NextEventPrediction &&
            estimatedAt == other.estimatedAt &&
            typicalInterval == other.typicalInterval &&
            fromNow == other.fromNow &&
            sampleSize == other.sampleSize &&
            confidence == other.confidence &&
            nextCycleAt == other.nextCycleAt &&
            babyInterval == other.babyInterval &&
            ageBandInterval == other.ageBandInterval &&
            ageBandDailySleep == other.ageBandDailySleep &&
            usedAgeBand == other.usedAgeBand;
  }

  @override
  int get hashCode => Object.hash(
    estimatedAt,
    typicalInterval,
    fromNow,
    sampleSize,
    confidence,
    nextCycleAt,
    babyInterval,
    ageBandInterval,
    ageBandDailySleep,
    usedAgeBand,
  );
}
