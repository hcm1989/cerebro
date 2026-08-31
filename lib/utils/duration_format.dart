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
