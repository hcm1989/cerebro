import '../models/feeding.dart';
import '../models/next_event_prediction.dart';
import '../models/sleep_session.dart';
import 'date_utils.dart';

class Predictor {
  static const Duration _maxFeedingGap = Duration(hours: 8);
  static const int _sampleWindow = 8;

  static NextEventPrediction nextFeeding(
    List<Feeding> feedings, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    if (feedings.length < 2) return _none(clock);

    final sorted = [...feedings]..sort((a, b) => a.at.compareTo(b.at));
    final intervals = <Duration>[];
    for (var i = 1; i < sorted.length; i++) {
      final gap = sorted[i].at.difference(sorted[i - 1].at);
      if (gap > _maxFeedingGap || gap.isNegative) continue;
      intervals.add(gap);
    }
    if (intervals.isEmpty) return _none(clock);

    final kept = _lastN(intervals, _sampleWindow);
    final typical = _medianDuration(kept);
    final estimatedAt = sorted.last.at.add(typical);
    return NextEventPrediction(
      estimatedAt: estimatedAt,
      typicalInterval: typical,
      fromNow: estimatedAt.difference(clock),
      sampleSize: kept.length,
      confidence: _confidence(kept),
    );
  }

  static NextEventPrediction nextSleep(
    List<SleepSession> sessions, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final completed = [
      for (final session in sessions)
        if (session.end != null) session,
    ]..sort((a, b) => a.start.compareTo(b.start));

    final gaps = <Duration>[];
    for (var i = 1; i < completed.length; i++) {
      final gap = completed[i].start.difference(completed[i - 1].end!);
      if (gap.isNegative) continue;
      gaps.add(gap);
    }
    final keptGaps = _lastN(gaps, _sampleWindow);

    if (keptGaps.length >= 3) {
      final typical = _medianDuration(keptGaps);
      final anchor = _sleepAnchor(sessions);
      if (anchor == null) return _none(clock);
      final estimatedAt = anchor.add(typical);
      return NextEventPrediction(
        estimatedAt: estimatedAt,
        typicalInterval: typical,
        fromNow: estimatedAt.difference(clock),
        sampleSize: keptGaps.length,
        confidence: _confidence(keptGaps),
      );
    }

    return _sleepClockFallback(sessions, clock, keptGaps);
  }

  static NextEventPrediction _sleepClockFallback(
    List<SleepSession> sessions,
    DateTime clock,
    List<Duration> gaps,
  ) {
    final startMicros = [
      for (final session in sessions)
        if (isWithinLastNLocalDays(session.start, 7, now: clock))
          session.start.difference(startOfLocalDay(session.start)).inMicroseconds,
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
    );
  }

  static DateTime? _sleepAnchor(List<SleepSession> sessions) {
    if (sessions.isEmpty) return null;
    final sorted = [...sessions]..sort((a, b) => a.start.compareTo(b.start));
    final last = sorted.last;
    return last.end ?? last.start;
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
