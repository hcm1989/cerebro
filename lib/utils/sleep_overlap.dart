import '../models/sleep_session.dart';
import 'baby_scope.dart';

/// End used for overlap. An open sleep runs until [now], not a guessed wake time.
DateTime effectiveSleepEnd(SleepSession sleep, DateTime now) => sleep.end ?? now;

/// Half-open [start, end). The wake instant is outside the sleep.
/// A backwards or empty row contains nothing.
bool timestampInsideSleep(DateTime at, SleepSession sleep, DateTime now) {
  final end = effectiveSleepEnd(sleep, now);
  if (!end.isAfter(sleep.start)) return false;
  return !at.isBefore(sleep.start) && at.isBefore(end);
}

/// (start, end), both ends open. Prefers a sleep that already covers [at].
bool timestampStrictlyInsideSleep(
  DateTime at,
  SleepSession sleep,
  DateTime now,
) {
  final end = effectiveSleepEnd(sleep, now);
  return at.isAfter(sleep.start) && at.isBefore(end);
}

/// Sleeps for [babyId]. A different baby's id is ignored. An empty id on a
/// stored row still matches, same as the rest of the tracker.
List<SleepSession> sleepsOfBaby(Iterable<SleepSession> sleeps, String babyId) {
  return [
    for (final sleep in sleeps)
      if (matchesActiveBaby(sleep.babyId, babyId)) sleep,
  ];
}

/// Positive-length overlap of half-open ranges. Touching at an endpoint
/// does not overlap: a sleep may start when another ends.
bool sleepRangesOverlap({
  required DateTime start,
  required DateTime? end,
  required SleepSession other,
  required DateTime now,
}) {
  final newEnd = end ?? now;
  final otherEnd = effectiveSleepEnd(other, now);
  if (newEnd.isBefore(start) || otherEnd.isBefore(other.start)) return false;
  final newPoint = !newEnd.isAfter(start);
  final otherPoint = !otherEnd.isAfter(other.start);
  if (newPoint && otherPoint) return false;
  if (newPoint) return timestampInsideSleep(start, other, now);
  if (otherPoint) {
    return !other.start.isBefore(start) && other.start.isBefore(newEnd);
  }
  return start.isBefore(otherEnd) && other.start.isBefore(newEnd);
}

/// Earliest sleep whose range overlaps [start]–[end]. Skips [ignoreId].
SleepSession? overlappingSleep({
  required DateTime start,
  required DateTime? end,
  required Iterable<SleepSession> sleeps,
  required DateTime now,
  String? ignoreId,
}) {
  SleepSession? best;
  for (final sleep in sleeps) {
    if (ignoreId != null && ignoreId.isNotEmpty && sleep.id == ignoreId) {
      continue;
    }
    if (!sleepRangesOverlap(start: start, end: end, other: sleep, now: now)) {
      continue;
    }
    if (best == null || sleep.start.isBefore(best.start)) best = sleep;
  }
  return best;
}

bool sleepIntervalOverlaps({
  required DateTime start,
  required DateTime? end,
  required Iterable<SleepSession> sleeps,
  required DateTime now,
  String? ignoreId,
}) {
  for (final sleep in sleeps) {
    if (ignoreId != null && ignoreId.isNotEmpty && sleep.id == ignoreId) {
      continue;
    }
    if (sleepRangesOverlap(start: start, end: end, other: sleep, now: now)) {
      return true;
    }
  }
  return false;
}

/// Prefers a sleep that strictly contains [at], then the latest start.
SleepSession? sleepContaining(
  DateTime at,
  Iterable<SleepSession> sleeps,
  DateTime now, {
  String? ignoreId,
}) {
  SleepSession? best;
  var bestStrict = false;
  for (final sleep in sleeps) {
    if (ignoreId != null && ignoreId.isNotEmpty && sleep.id == ignoreId) {
      continue;
    }
    if (!timestampInsideSleep(at, sleep, now)) continue;
    final strict = timestampStrictlyInsideSleep(at, sleep, now);
    final laterStart = best == null || sleep.start.isAfter(best.start);
    final prefer = best == null ||
        (strict && !bestStrict) ||
        (strict == bestStrict && laterStart);
    if (prefer) {
      best = sleep;
      bestStrict = strict;
    }
  }
  return best;
}
