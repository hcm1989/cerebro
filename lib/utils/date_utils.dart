bool isSameLocalDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

DateTime startOfLocalDay(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

/// Local calendar date from [date] with [hour]:[minute] (seconds = 0).
DateTime combineLocalDateAndTime(DateTime date, int hour, int minute) {
  return DateTime(date.year, date.month, date.day, hour, minute);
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
