import '../models/feeding.dart';
import '../models/next_event_prediction.dart';
import '../models/sleep_session.dart';
import 'date_utils.dart';

class Predictor {
  static const Duration _maxFeedingGap = Duration(hours: 8);
  static const int _sampleWindow = 8;
  static const int _maxCycleLoops = 48;

  /// Weight of this baby's median vs the age-band default.
  /// 0 samples → all age-band; 6+ samples → 85% this baby.
  static double babyBlendWeight(int sampleSize) {
    if (sampleSize <= 0) return 0;
    final weight = sampleSize / 6.0;
    if (weight > 0.85) return 0.85;
    return weight;
  }

  static Duration blendIntervals({
    required Duration? babyInterval,
    required Duration? ageBandInterval,
    required int sampleSize,
  }) {
    final baby = babyInterval;
    final band = ageBandInterval;
    if (baby == null || baby <= Duration.zero) {
      if (band == null || band <= Duration.zero) return Duration.zero;
      return band;
    }
    if (band == null || band <= Duration.zero) return baby;
    final babyWeight = babyBlendWeight(sampleSize);
    final bandWeight = 1.0 - babyWeight;
    final micros =
        (baby.inMicroseconds * babyWeight + band.inMicroseconds * bandWeight)
            .round();
    return Duration(microseconds: micros);
  }

  static NextEventPrediction nextFeeding(
    List<Feeding> feedings, {
    DateTime? now,
    Duration? ageBandInterval,
  }) {
    final clock = (now ?? DateTime.now()).toLocal();
    if (feedings.isEmpty) return _none(clock);

    final sorted = [...feedings]..sort((a, b) => a.at.compareTo(b.at));
    final times = [for (final feeding in sorted) feeding.at.toLocal()];

    final filtered = <Duration>[];
    final positive = <Duration>[];
    for (var i = 1; i < times.length; i++) {
      final gap = times[i].difference(times[i - 1]);
      if (gap <= Duration.zero) continue;
      positive.add(gap);
      if (gap <= _maxFeedingGap) filtered.add(gap);
    }

    Duration? babyTypical;
    var kept = <Duration>[];
    if (filtered.isNotEmpty) {
      kept = _lastN(filtered, _sampleWindow);
      babyTypical = _medianDuration(kept);
    } else if (positive.isNotEmpty) {
      kept = _lastN(positive, _sampleWindow);
      babyTypical = _averageDuration(kept);
    }

    final blended = blendIntervals(
      babyInterval: babyTypical,
      ageBandInterval: ageBandInterval,
      sampleSize: kept.length,
    );
    if (blended <= Duration.zero) return _none(clock);

    return _fromInterval(
      lastEvent: times.last,
      interval: blended,
      clock: clock,
      samples: kept,
      babyInterval: babyTypical,
      ageBandInterval: ageBandInterval,
    );
  }

  static NextEventPrediction nextSleep(
    List<SleepSession> sessions, {
    DateTime? now,
    Duration? ageBandWakeInterval,
    Duration? ageBandDailySleep,
  }) {
    final clock = (now ?? DateTime.now()).toLocal();
    final completed = [
      for (final session in sessions)
        if (session.end != null) session,
    ]..sort((a, b) => a.start.compareTo(b.start));

    final gaps = <Duration>[];
    for (var i = 1; i < completed.length; i++) {
      final gap = completed[i].start.toLocal().difference(
        completed[i - 1].end!.toLocal(),
      );
      if (gap <= Duration.zero) continue;
      gaps.add(gap);
    }
    final keptGaps = _lastN(gaps, _sampleWindow);
    final babyTypical =
        keptGaps.isEmpty ? null : _medianDuration(keptGaps);
    final anchor = _sleepAnchor(sessions);
    final hasBand =
        ageBandWakeInterval != null && ageBandWakeInterval > Duration.zero;

    if (anchor != null && (keptGaps.length >= 3 || hasBand)) {
      final blended = blendIntervals(
        babyInterval: babyTypical,
        ageBandInterval: ageBandWakeInterval,
        sampleSize: keptGaps.length,
      );
      if (blended > Duration.zero) {
        return _fromInterval(
          lastEvent: anchor,
          interval: blended,
          clock: clock,
          samples: keptGaps,
          babyInterval: babyTypical,
          ageBandInterval: ageBandWakeInterval,
          ageBandDailySleep: ageBandDailySleep,
        );
      }
    }

    return _sleepClockFallback(
      sessions,
      clock,
      keptGaps,
      ageBandDailySleep: ageBandDailySleep,
    );
  }

  static NextEventPrediction _fromInterval({
    required DateTime lastEvent,
    required Duration interval,
    required DateTime clock,
    required List<Duration> samples,
    Duration? babyInterval,
    Duration? ageBandInterval,
    Duration? ageBandDailySleep,
  }) {
    final usedAgeBand =
        ageBandInterval != null && ageBandInterval > Duration.zero;
    final estimatedAt = lastEvent.add(interval);
    final PredictionConfidence confidence;
    if (samples.length >= 3) {
      confidence = _confidence(samples);
    } else if (usedAgeBand) {
      confidence = PredictionConfidence.low;
    } else {
      confidence = PredictionConfidence.none;
    }
    return NextEventPrediction(
      estimatedAt: estimatedAt,
      typicalInterval: interval,
      fromNow: estimatedAt.difference(clock),
      sampleSize: samples.length,
      confidence: confidence,
      nextCycleAt: _nextCycleAt(estimatedAt, interval, clock),
      babyInterval: babyInterval,
      ageBandInterval: ageBandInterval,
      ageBandDailySleep: ageBandDailySleep,
      usedAgeBand: usedAgeBand,
    );
  }

  static NextEventPrediction _sleepClockFallback(
    List<SleepSession> sessions,
    DateTime clock,
    List<Duration> gaps, {
    Duration? ageBandDailySleep,
  }) {
    final startMicros = [
      for (final session in sessions)
        if (isWithinLastNLocalDays(session.start.toLocal(), 7, now: clock))
          session.start.toLocal().difference(
            startOfLocalDay(session.start.toLocal()),
          ).inMicroseconds,
    ];
    if (startMicros.isEmpty) return _none(clock);

    final medianMicros = _medianInt(startMicros);
    var estimatedAt = startOfLocalDay(clock).add(
      Duration(microseconds: medianMicros),
    );
    if (!estimatedAt.isAfter(clock)) {
      estimatedAt = estimatedAt.add(const Duration(days: 1));
    }

    return NextEventPrediction(
      estimatedAt: estimatedAt,
      typicalInterval: gaps.isEmpty ? Duration.zero : _medianDuration(gaps),
      fromNow: estimatedAt.difference(clock),
      sampleSize: startMicros.length,
      confidence: _confidenceFromValues(startMicros, guardZeroMedian: false),
      ageBandDailySleep: ageBandDailySleep,
    );
  }

  static DateTime? _sleepAnchor(List<SleepSession> sessions) {
    if (sessions.isEmpty) return null;
    final sorted = [...sessions]..sort((a, b) => a.start.compareTo(b.start));
    final last = sorted.last;
    return (last.end ?? last.start).toLocal();
  }

  static DateTime? _nextCycleAt(
    DateTime estimatedAt,
    Duration interval,
    DateTime clock,
  ) {
    if (!estimatedAt.isBefore(clock) || interval <= Duration.zero) {
      return null;
    }
    var next = estimatedAt;
    for (var i = 0; i < _maxCycleLoops; i++) {
      next = next.add(interval);
      if (next.isAfter(clock)) return next;
    }
    return null;
  }

  static NextEventPrediction _none(DateTime clock) {
    return NextEventPrediction(
      estimatedAt: clock,
      typicalInterval: Duration.zero,
      fromNow: Duration.zero,
      sampleSize: 0,
      confidence: PredictionConfidence.none,
    );
  }

  static PredictionConfidence _confidence(List<Duration> samples) {
    return _confidenceFromValues([
      for (final sample in samples) sample.inMicroseconds,
    ]);
  }

  static PredictionConfidence _confidenceFromValues(
    List<int> samples, {
    bool guardZeroMedian = true,
  }) {
    if (samples.length < 3) return PredictionConfidence.none;
    final sorted = [...samples]..sort();
    final median = _medianSorted(sorted);
    if (guardZeroMedian && median == 0) return PredictionConfidence.none;
    final iqr = _iqrSorted(sorted);
    if (median == 0) {
      return iqr == 0
          ? PredictionConfidence.high
          : PredictionConfidence.low;
    }
    if (iqr / median > 0.4) return PredictionConfidence.low;
    return PredictionConfidence.high;
  }

  static Duration _medianDuration(List<Duration> values) {
    if (values.isEmpty) return Duration.zero;
    return Duration(
      microseconds: _medianInt([
        for (final value in values) value.inMicroseconds,
      ]),
    );
  }

  static Duration _averageDuration(List<Duration> values) {
    if (values.isEmpty) return Duration.zero;
    var total = 0;
    for (final value in values) {
      total += value.inMicroseconds;
    }
    return Duration(microseconds: total ~/ values.length);
  }

  static int _medianInt(List<int> values) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    return _medianSorted(sorted);
  }

  static int _medianSorted(List<int> sorted) {
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) ~/ 2;
  }

  /// Tukey hinges: median of each half, excluding the overall median when odd.
  static int _iqrSorted(List<int> sorted) {
    if (sorted.length < 2) return 0;
    final n = sorted.length;
    final lower = sorted.sublist(0, n ~/ 2);
    final upper = sorted.sublist(n.isOdd ? n ~/ 2 + 1 : n ~/ 2);
    if (lower.isEmpty || upper.isEmpty) return 0;
    return _medianSorted(upper) - _medianSorted(lower);
  }

  static List<T> _lastN<T>(List<T> items, int n) {
    if (items.length <= n) return items;
    return items.sublist(items.length - n);
  }
}
