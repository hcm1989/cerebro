String formatHoursMinutes(Duration duration) {
  final negative = duration.isNegative;
  final abs = duration.abs();
  final hours = abs.inHours;
  final minutes = abs.inMinutes.remainder(60);
  final sign = negative ? '-' : '';
  if (hours == 0) {
    return '$sign${minutes}m';
  }
  return '$sign${hours}h ${minutes}m';
}
