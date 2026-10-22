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

/// Day-card sleep label. Minutes stay two digits so "13h 05m" fits whole.
String formatSummarySleep(Duration duration) {
  final negative = duration.isNegative;
  final abs = duration.abs();
  final hours = abs.inHours;
  final minutes = abs.inMinutes.remainder(60);
  final sign = negative ? '-' : '';
  if (hours == 0) {
    return '$sign${minutes}m';
  }
  final mm = minutes.toString().padLeft(2, '0');
  return '$sign${hours}h ${mm}m';
}

String formatClockDuration(Duration duration) {
  final abs = duration.abs();
  final hours = abs.inHours;
  final minutes = abs.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = abs.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}
