import '../models/sleep_session.dart';
import 'date_utils.dart';

/// In-progress sleep longer than this is ignored in statistics.
const staleInProgressSleep = Duration(hours: 16);

/// Hard cap so a day's sleep bar cannot exceed 24h.
const maxSleepPerLocalDay = Duration(hours: 24);

/// One calendar day's slice of a sleep interval, after local-midnight split.
class SleepDaySlice {
  const SleepDaySlice({required this.day, required this.duration});

  /// Local midnight of the calendar day this slice belongs to.
  final DateTime day;
  final Duration duration;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SleepDaySlice && day == other.day && duration == other.duration;
  }

  @override
  int get hashCode => Object.hash(day, duration);
}

/// Next local midnight after [day] (calendar date, not +24h).
DateTime nextLocalMidnight(DateTime day) {
  final start = startOfLocalDay(day);
  return DateTime(start.year, start.month, start.day + 1);
}

/// End instant used for stats: completed [endAt], or [now] if still open.
///
/// Returns `null` when the open session is stale (> 16h), so a forgotten
/// "A dormir" does not dump 22h onto one bar.
DateTime? sleepStatsEnd(
  DateTime startAt,
  DateTime? endAt, {
  DateTime? now,
}) {
  if (endAt != null) return endAt;
  final clock = now ?? DateTime.now();
  if (clock.difference(startAt) > staleInProgressSleep) return null;
  return clock;
}

/// Splits [startAt]–[endAt] on every local midnight.
///
/// Monday 22:00 → Tuesday 08:00 yields Monday 2h and Tuesday 8h.
/// Remaining sleep after midnight counts on the next calendar day.
/// Does not assign the full duration to the start day or the end day.
List<SleepDaySlice> splitSleepByLocalMidnight(
  DateTime startAt,
  DateTime endAt,
) {
  final start = startAt.toLocal();
  final end = endAt.toLocal();
  if (!end.isAfter(start)) return const [];

  final slices = <SleepDaySlice>[];
  var cursor = start;
  while (cursor.isBefore(end)) {
    final day = startOfLocalDay(cursor);
    final midnight = nextLocalMidnight(day);
    if (!midnight.isAfter(cursor)) break;
    final sliceEnd = end.isBefore(midnight) ? end : midnight;
    final duration = sliceEnd.difference(cursor);
    if (duration > Duration.zero) {
      slices.add(SleepDaySlice(day: day, duration: duration));
    }
    cursor = midnight;
  }
  return slices;
}

/// Duration of [startAt]–[endAt] that falls on [day] after midnight split.
Duration sleepSliceOnLocalDay(
  DateTime startAt,
  DateTime endAt,
  DateTime day,
) {
  final start = startAt.toLocal();
  final end = endAt.toLocal();
  if (!end.isAfter(start)) return Duration.zero;
  final dayStart = startOfLocalDay(day);
  final dayEnd = nextLocalMidnight(dayStart);
  final sliceStart = start.isAfter(dayStart) ? start : dayStart;
  final sliceEnd = end.isBefore(dayEnd) ? end : dayEnd;
  if (!sliceEnd.isAfter(sliceStart)) return Duration.zero;
  return sliceEnd.difference(sliceStart);
}

Duration sleepSessionSliceOnLocalDay(
  SleepSession session,
  DateTime day, {
  DateTime? now,
}) {
  final end = sleepStatsEnd(session.start, session.end, now: now);
  if (end == null) return Duration.zero;
  return sleepSliceOnLocalDay(session.start, end, day);
}

Duration sleepTotalOnLocalDay(
  Iterable<SleepSession> sessions,
  DateTime day, {
  DateTime? now,
}) {
  var total = Duration.zero;
  for (final session in sessions) {
    total += sleepSessionSliceOnLocalDay(session, day, now: now);
  }
  if (total > maxSleepPerLocalDay) return maxSleepPerLocalDay;
  return total;
}

double sleepHoursOnLocalDay(
  Iterable<SleepSession> sessions,
  DateTime day, {
  DateTime? now,
}) {
  return sleepTotalOnLocalDay(sessions, day, now: now).inMicroseconds /
      Duration.microsecondsPerHour;
}

List<SleepDaySlice> splitSleepSessionByLocalMidnight(
  SleepSession session, {
  DateTime? now,
}) {
  final end = sleepStatsEnd(session.start, session.end, now: now);
  if (end == null) return const [];
  return splitSleepByLocalMidnight(session.start, end);
}
