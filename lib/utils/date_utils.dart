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
