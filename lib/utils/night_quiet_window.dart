import '../models/sleep_session.dart';

enum NightQuietCause { none, window, nightSleep }

/// Quiet window learned from baby [SleepSession] rows (local timezone).
class NightQuietWindow {
  const NightQuietWindow({
    required this.startMinutes,
    required this.endMinutes,
    required this.patternStartMinutes,
    required this.patternEndMinutes,
    required this.fromData,
  });

  static const fallbackStartMinutes = 30; // 00:30
  static const fallbackEndMinutes = 8 * 60; // 08:00
  static const minNights = 5;
  static const minNightHours = 4;
  static const lateStartHour = 20;
  static const startLeadMinutes = 30;
  static const minutesPerDay = 24 * 60;

  static const fallback = NightQuietWindow(
    startMinutes: fallbackStartMinutes,
    endMinutes: fallbackEndMinutes,
    patternStartMinutes: fallbackStartMinutes,
    patternEndMinutes: fallbackEndMinutes,
    fromData: false,
  );

  /// Quiet window start (minutes from local midnight).
  final int startMinutes;

  /// Quiet window end (minutes from local midnight).
  final int endMinutes;

  /// Median sleep start, before the 30-minute lead.
  final int patternStartMinutes;

  /// Median sleep end (rows with null end skipped).
  final int patternEndMinutes;

  final bool fromData;

  String get patternLabel {
    return '${formatClock(patternStartMinutes)}–${formatClock(patternEndMinutes)}';
  }

  NightQuietWindow copyWith({
    int? startMinutes,
    int? endMinutes,
    int? patternStartMinutes,
    int? patternEndMinutes,
    bool? fromData,
  }) {
    return NightQuietWindow(
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      patternStartMinutes: patternStartMinutes ?? this.patternStartMinutes,
      patternEndMinutes: patternEndMinutes ?? this.patternEndMinutes,
      fromData: fromData ?? this.fromData,
    );
  }

  /// Local-timezone nights: duration >= 4h or start hour >= 20.
  /// Needs 5 nights; else 00:30–08:00.
  static NightQuietWindow fromSleeps(
    Iterable<SleepSession> sleeps, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final nights = <SleepSession>[];
    for (final session in sleeps) {
      if (isNightSleep(session, now: clock)) nights.add(session);
    }
    if (nights.length < minNights) return fallback;

    final starts = [
      for (final session in nights) clockMinutes(session.start.toLocal()),
    ];
    final ends = [
      for (final session in nights)
        if (session.end != null) clockMinutes(session.end!.toLocal()),
    ];

    final medianStart = circularMedianStarts(starts);
    final medianEnd = ends.isEmpty ? fallbackEndMinutes : medianLinear(ends);
    final quietStart = wrapMinutes(medianStart - startLeadMinutes);

    return NightQuietWindow(
      startMinutes: quietStart,
      endMinutes: medianEnd,
      patternStartMinutes: medianStart,
      patternEndMinutes: medianEnd,
      fromData: true,
    );
  }

  static bool isNightSleep(SleepSession session, {DateTime? now}) {
    final start = session.start.toLocal();
    if (start.hour >= lateStartHour) return true;
    final end = session.end?.toLocal() ?? (now ?? DateTime.now()).toLocal();
    return !end.difference(start).isNegative &&
        end.difference(start) >= const Duration(hours: minNightHours);
  }

  static bool hasInProgressSleep(Iterable<SleepSession> sleeps) {
    for (final session in sleeps) {
      if (session.end == null) return true;
    }
    return false;
  }

  /// In-progress sleep that started at or after 20:00 local. Daytime naps
  /// and accidental 0-minute sessions are not night quiet.
  static bool hasNightSleepInProgress(Iterable<SleepSession> sleeps) {
    for (final session in sleeps) {
      if (session.end != null) continue;
      if (session.start.toLocal().hour >= lateStartHour) return true;
    }
    return false;
  }

  bool contains(DateTime at) {
    return isInWindow(at, startMinutes: startMinutes, endMinutes: endMinutes);
  }

  /// Quiet for feeding when enabled and now is in [start, end) or a night
  /// sleep is in progress. Medicine is not suppressed.
  bool isNightQuiet({
    required DateTime now,
    required Iterable<SleepSession> sleeps,
    bool quietEnabled = true,
  }) {
    return nightQuietCause(
          now: now,
          sleeps: sleeps,
          quietEnabled: quietEnabled,
        ) !=
        NightQuietCause.none;
  }

  NightQuietCause nightQuietCause({
    required DateTime now,
    required Iterable<SleepSession> sleeps,
    bool quietEnabled = true,
  }) {
    if (!quietEnabled) return NightQuietCause.none;
    if (hasNightSleepInProgress(sleeps)) return NightQuietCause.nightSleep;
    if (contains(now)) return NightQuietCause.window;
    return NightQuietCause.none;
  }

  /// Feeding (3h) reminder only. Medicine is not suppressed.
  bool suppressesFeeding({
    required DateTime now,
    required Iterable<SleepSession> sleeps,
    bool quietEnabled = true,
  }) {
    return isNightQuiet(
      now: now,
      sleeps: sleeps,
      quietEnabled: quietEnabled,
    );
  }

  static bool isInWindow(
    DateTime at, {
    required int startMinutes,
    required int endMinutes,
  }) {
    final local = at.toLocal();
    final clock = local.hour * 60 + local.minute;
    final start = wrapMinutes(startMinutes);
    final end = wrapMinutes(endMinutes);
    if (start == end) return false;
    if (start < end) return clock >= start && clock < end;
    return clock >= start || clock < end;
  }

  /// If [at] is inside the window, returns the next local window end.
  static DateTime postponeToWindowEnd(
    DateTime at, {
    required int startMinutes,
    required int endMinutes,
  }) {
    if (!isInWindow(
      at,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    )) {
      return at;
    }
    final local = at.toLocal();
    final end = wrapMinutes(endMinutes);
    var open = DateTime(
      local.year,
      local.month,
      local.day,
      end ~/ 60,
      end % 60,
    );
    if (!open.isAfter(local)) {
      open = open.add(const Duration(days: 1));
    }
    return open;
  }

  static int clockMinutes(DateTime local) => local.hour * 60 + local.minute;

  static int wrapMinutes(int minutes) {
    final mod = minutes % minutesPerDay;
    return mod < 0 ? mod + minutesPerDay : mod;
  }

  /// Night starts cluster around midnight: 00:00–11:59 shift +24h.
  static int circularMedianStarts(List<int> minutes) {
    if (minutes.isEmpty) return fallbackStartMinutes;
    final shifted = [
      for (final value in minutes)
        wrapMinutes(value) < 12 * 60
            ? wrapMinutes(value) + minutesPerDay
            : wrapMinutes(value),
    ];
    return wrapMinutes(medianLinear(shifted));
  }

  static int medianLinear(List<int> values) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return ((sorted[mid - 1] + sorted[mid]) / 2).round();
  }

  static String formatClock(int minutes) {
    final wrapped = wrapMinutes(minutes);
    final hour = wrapped ~/ 60;
    final minute = wrapped % 60;
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}
