bool isSameLocalDay(DateTime a, DateTime b) {
  final localA = a.toLocal();
  final localB = b.toLocal();
  return localA.year == localB.year &&
      localA.month == localB.month &&
      localA.day == localB.day;
}

DateTime startOfLocalDay(DateTime date) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Local calendar date [days] after [date] (DST-safe).
DateTime addLocalDays(DateTime date, int days) {
  final start = startOfLocalDay(date);
  return DateTime(start.year, start.month, start.day + days);
}

/// Monday 00:00 local of the week containing [date].
DateTime startOfLocalWeek(DateTime date) {
  final start = startOfLocalDay(date);
  return addLocalDays(start, -(start.weekday - DateTime.monday));
}

/// Half-open local week `[monday, nextMonday)`.
bool isInLocalWeek(DateTime timestamp, DateTime monday) {
  final start = startOfLocalWeek(monday);
  final end = addLocalDays(start, 7);
  final localTs = timestamp.toLocal();
  return !localTs.isBefore(start) && localTs.isBefore(end);
}

/// Next local [weekday] at [hour]:[minute] strictly after [now].
DateTime nextWeekdayTime(
  DateTime now, {
  required int weekday,
  required int hour,
  required int minute,
}) {
  final local = now.toLocal();
  var candidate = DateTime(local.year, local.month, local.day, hour, minute);
  final daysAhead = (weekday - candidate.weekday + 7) % 7;
  candidate = addLocalDays(candidate, daysAhead);
  candidate = DateTime(
    candidate.year,
    candidate.month,
    candidate.day,
    hour,
    minute,
  );
  if (!candidate.isAfter(local)) {
    candidate = addLocalDays(candidate, 7);
    candidate = DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      hour,
      minute,
    );
  }
  return candidate;
}

DateTime endOfLocalDayExclusive(DateTime day) {
  return startOfLocalDay(day).add(const Duration(days: 1));
}

/// Half-open local-day range `[startOfDay, endOfDay)`.
bool isInLocalDayRange(DateTime timestamp, DateTime day) {
  final localTs = timestamp.toLocal();
  final start = startOfLocalDay(day);
  final end = endOfLocalDayExclusive(day);
  return !localTs.isBefore(start) && localTs.isBefore(end);
}

/// Local calendar date from [date] with [hour]:[minute] (seconds = 0).
DateTime combineLocalDateAndTime(DateTime date, int hour, int minute) {
  final local = date.toLocal();
  return DateTime(local.year, local.month, local.day, hour, minute);
}

/// Inclusive local-day window `[today-(n-1), today]`.
bool isWithinLastNLocalDays(DateTime date, int n, {DateTime? now}) {
  final today = startOfLocalDay(now ?? DateTime.now());
  final start = today.subtract(Duration(days: n - 1));
  final day = startOfLocalDay(date);
  return !day.isBefore(start) && !day.isAfter(today);
}

List<T> lastNDays<T>(
  Iterable<T> items,
  DateTime Function(T item) timestamp, {
  int n = 7,
  DateTime? now,
}) {
  return [
    for (final item in items)
      if (isWithinLastNLocalDays(timestamp(item), n, now: now)) item,
  ];
}
