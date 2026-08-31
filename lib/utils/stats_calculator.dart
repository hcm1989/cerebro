import '../models/feeding.dart';
import '../models/mother_sleep.dart';
import '../models/period_stats.dart';
import '../models/sleep_session.dart';
import '../models/weight_entry.dart';
import 'date_utils.dart';

class StatsCalculator {
  static Duration averageSleepDuration(List<SleepSession> sessions) {
    if (sessions.isEmpty) return Duration.zero;
    var totalMicros = 0;
    for (final session in sessions) {
      totalMicros += session.duration.inMicroseconds;
    }
    return Duration(microseconds: totalMicros ~/ sessions.length);
  }

  static Duration averageFeedingInterval(List<Feeding> feedings) {
    if (feedings.length < 2) return Duration.zero;
    final sorted = [...feedings]..sort((a, b) => a.at.compareTo(b.at));
    var totalMicros = 0;
    for (var i = 1; i < sorted.length; i++) {
      totalMicros += sorted[i].at.difference(sorted[i - 1].at).inMicroseconds;
    }
    return Duration(microseconds: totalMicros ~/ (sorted.length - 1));
  }

  static Duration medianFeedingInterval(List<Feeding> feedings) {
    if (feedings.length < 2) return Duration.zero;
    final sorted = [...feedings]..sort((a, b) => a.at.compareTo(b.at));
    final intervals = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      intervals.add(sorted[i].at.difference(sorted[i - 1].at).inMicroseconds);
    }
    intervals.sort();
    final mid = intervals.length ~/ 2;
    if (intervals.length.isOdd) {
      return Duration(microseconds: intervals[mid]);
    }
    return Duration(
      microseconds: (intervals[mid - 1] + intervals[mid]) ~/ 2,
    );
  }

  static double? babyWeightGainGramsPerDay(List<WeightEntry> entries) {
    final baby = _sortedBabyWeights(entries);
    if (baby.length < 2) return null;
    return _gainGramsPerDay(baby.first, baby.last);
  }

  static double? babyWeightGainGramsPerWeek(List<WeightEntry> entries) {
    final perDay = babyWeightGainGramsPerDay(entries);
    if (perDay == null) return null;
    return perDay * 7;
  }

  static double? lastIntervalGainGramsPerDay(List<WeightEntry> entries) {
    final baby = _sortedBabyWeights(entries);
    if (baby.length < 2) return null;
    return _gainGramsPerDay(baby[baby.length - 2], baby.last);
  }

  static WeightTrend babyWeightTrend(List<WeightEntry> entries) {
    final overall = babyWeightGainGramsPerDay(entries);
    final last = lastIntervalGainGramsPerDay(entries);
    if (overall == null || last == null) return WeightTrend.unknown;
    if ((last - overall).abs() < 5) return WeightTrend.stable;
    return last > overall ? WeightTrend.rising : WeightTrend.falling;
  }

  static double? motherWeightDeltaKg(List<WeightEntry> entries) {
    final mother = _sortedMotherWeights(entries);
    if (mother.length < 2) return null;
    if (_localDateSpanDays(mother.first.date, mother.last.date) <= 0) {
      return null;
    }
    return mother.last.kg - mother.first.kg;
  }

  static List<DailyMetric> sleepHoursByDay(
    List<SleepSession> sessions, {
    int days = 14,
    DateTime? now,
  }) {
    return [
      for (final day in _lastLocalDays(days: days, now: now))
        DailyMetric(
          day: day,
          value: _sleepSecondsStartingOn(sessions, day) / 3600,
        ),
    ];
  }

  static Duration averageMotherSleepDuration(List<MotherSleep> sessions) {
    if (sessions.isEmpty) return Duration.zero;
    var totalMicros = 0;
    for (final session in sessions) {
      totalMicros += session.duration.inMicroseconds;
    }
    return Duration(microseconds: totalMicros ~/ sessions.length);
  }

  static List<DailyMetric> motherSleepHoursByDay(
    List<MotherSleep> sessions, {
    int days = 14,
    DateTime? now,
  }) {
    return [
      for (final day in _lastLocalDays(days: days, now: now))
        DailyMetric(
          day: day,
          value: _motherSleepSecondsStartingOn(sessions, day) / 3600,
        ),
    ];
  }

  static List<DailyMetric> feedingCountByDay(
    List<Feeding> feedings, {
    int days = 14,
    DateTime? now,
  }) {
    return [
      for (final day in _lastLocalDays(days: days, now: now))
        DailyMetric(
          day: day,
          value: _feedingCountOn(feedings, day).toDouble(),
        ),
    ];
  }

  static List<WeightEntry> _sortedBabyWeights(List<WeightEntry> entries) {
    final baby = [
      for (final entry in entries)
        if (entry.subject == WeightSubject.baby) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    return baby;
  }

  static List<WeightEntry> _sortedMotherWeights(List<WeightEntry> entries) {
    final mother = [
      for (final entry in entries)
        if (entry.subject == WeightSubject.mother) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    return mother;
  }

  static double? _gainGramsPerDay(WeightEntry first, WeightEntry last) {
    final days = _localDateSpanDays(first.date, last.date);
    if (days <= 0) return null;
    return (last.kg - first.kg) * 1000 / days;
  }

  static int _localDateSpanDays(DateTime a, DateTime b) {
    return DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;
  }

  static List<DateTime> _lastLocalDays({int days = 14, DateTime? now}) {
    final today = startOfLocalDay(now ?? DateTime.now());
    return [
      for (var i = days - 1; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
  }

  static int _sleepSecondsStartingOn(
    List<SleepSession> sessions,
    DateTime day,
  ) {
    var seconds = 0;
    for (final session in sessions) {
      if (isSameLocalDay(session.start, day)) {
        seconds += session.duration.inSeconds;
      }
    }
    return seconds;
  }

  static int _motherSleepSecondsStartingOn(
    List<MotherSleep> sessions,
    DateTime day,
  ) {
    var seconds = 0;
    for (final session in sessions) {
      if (isSameLocalDay(session.startAt, day)) {
        seconds += session.duration.inSeconds;
      }
    }
    return seconds;
  }

  static int _feedingCountOn(List<Feeding> feedings, DateTime day) {
    var count = 0;
    for (final feeding in feedings) {
      if (isSameLocalDay(feeding.at, day)) count++;
    }
    return count;
  }
}
