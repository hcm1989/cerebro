enum PredictionConfidence { none, low, high }

class NextEventPrediction {
  const NextEventPrediction({
    this.estimatedAt,
    this.typicalInterval = Duration.zero,
    this.fromNow,
    this.sampleSize = 0,
    this.confidence = PredictionConfidence.none,
  });

  final DateTime? estimatedAt;
  final Duration typicalInterval;
  final Duration? fromNow;
  final int sampleSize;
  final PredictionConfidence confidence;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NextEventPrediction &&
            estimatedAt == other.estimatedAt &&
            typicalInterval == other.typicalInterval &&
            fromNow == other.fromNow &&
            sampleSize == other.sampleSize &&
            confidence == other.confidence;
  }

  @override
  int get hashCode => Object.hash(
    estimatedAt,
    typicalInterval,
    fromNow,
    sampleSize,
    confidence,
  );
}
