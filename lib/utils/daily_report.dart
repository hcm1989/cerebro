import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/note.dart';
import '../models/sleep_cue.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';
import 'date_utils.dart';
import 'sleep_day_split.dart';
import 'stats_calculator.dart';

enum DailyReportVsYesterday {
  lessSleep,
  moreSleep,
  moreFeeds,
  fewerFeeds,
  similar,
}

class DailyReport {
  const DailyReport({
    required this.day,
    required this.feedingCount,
    required this.lastFeedingAt,
    required this.avgFeedingGap,
    required this.sleepTotal,
    required this.bedtime,
    required this.wakeAt,
    required this.diaperCount,
    required this.wetCount,
    required this.dirtyCount,
    required this.bothCount,
    required this.wipesUsed,
    required this.waterMl,
    required this.babyKg,
    required this.symptomCount,
    required this.medicationCount,
    required this.cueCount,
    required this.noteCount,
    this.vsYesterday,
    this.sleepDelta,
  });

  final DateTime day;
  final int feedingCount;
  final DateTime? lastFeedingAt;
  final Duration? avgFeedingGap;
  final Duration sleepTotal;
  final DateTime? bedtime;
  final DateTime? wakeAt;
  final int diaperCount;
  final int wetCount;
  final int dirtyCount;
  final int bothCount;
  final int wipesUsed;
  final int? waterMl;
  final double? babyKg;
  final int symptomCount;
  final int medicationCount;
  final int cueCount;
  final int noteCount;
  final DailyReportVsYesterday? vsYesterday;
  final Duration? sleepDelta;

  bool get isEmpty =>
      feedingCount == 0 &&
      sleepTotal <= Duration.zero &&
      bedtime == null &&
      wakeAt == null &&
      diaperCount == 0 &&
      waterMl == null &&
      babyKg == null &&
      symptomCount == 0 &&
      medicationCount == 0 &&
      cueCount == 0 &&
      noteCount == 0;

  int get healthCount => symptomCount + medicationCount;
}

DailyReport buildDailyReport({
  required DateTime day,
  required Iterable<Feeding> feedings,
  required Iterable<SleepSession> sleeps,
  required Iterable<Diaper> diapers,
  required Iterable<WaterEntry> waters,
  required Iterable<WeightEntry> weights,
  Iterable<Symptom> symptoms = const [],
  Iterable<Medication> medications = const [],
  Iterable<SleepCue> cues = const [],
  Iterable<Note> notes = const [],
  DailyReport? previous,
  DateTime? now,
}) {
  final localDay = startOfLocalDay(day);
  final clock = now ?? DateTime.now();
  final dayFeedings = feedingsOnDay(feedings, localDay);
  final dayDiapers = [
    for (final diaper in diapers)
      if (isInLocalDayRange(diaper.at, localDay)) diaper,
  ];
  final dayWaters = [
    for (final entry in waters)
      if (isInLocalDayRange(entry.at, localDay)) entry,
  ];
  final babyWeights = [
    for (final entry in weights)
      if (entry.subject == WeightSubject.baby &&
          isInLocalDayRange(entry.date, localDay))
        entry,
  ]..sort((a, b) => a.date.compareTo(b.date));

  DateTime? lastFeed;
  if (dayFeedings.isNotEmpty) {
    lastFeed = dayFeedings.first.at;
    for (final feeding in dayFeedings) {
      if (feeding.at.isAfter(lastFeed!)) lastFeed = feeding.at;
    }
  }

  Duration? avgGap;
  if (dayFeedings.length >= 2) {
    final gap = StatsCalculator.averageFeedingInterval(dayFeedings);
    if (gap > Duration.zero) avgGap = gap;
  }

  var wet = 0;
  var dirty = 0;
  var both = 0;
  var wipes = 0;
  for (final diaper in dayDiapers) {
    switch (diaper.kind) {
      case DiaperKind.wet:
        wet++;
      case DiaperKind.dirty:
        dirty++;
      case DiaperKind.both:
        both++;
    }
    wipes += diaper.wipesUsed < 0 ? 0 : diaper.wipesUsed;
  }

  int? waterMl;
  if (dayWaters.isNotEmpty) {
    var ml = 0;
    for (final entry in dayWaters) {
      ml += entry.ml;
    }
    waterMl = ml;
  }

  final night = _nightEdges(sleeps, localDay, clock);

  DailyReportVsYesterday? vs;
  Duration? sleepDelta;
  final sleepTotal = sleepTotalOnLocalDay(sleeps, localDay, now: clock);
  if (previous != null) {
    sleepDelta = sleepTotal - previous.sleepTotal;
    vs = _compare(sleepTotal, previous.sleepTotal, dayFeedings.length, previous.feedingCount);
    if (vs != DailyReportVsYesterday.lessSleep &&
        vs != DailyReportVsYesterday.moreSleep) {
      sleepDelta = null;
    }
  }

  return DailyReport(
    day: localDay,
    feedingCount: dayFeedings.length,
    lastFeedingAt: lastFeed,
    avgFeedingGap: avgGap,
    sleepTotal: sleepTotal,
    bedtime: night.bedtime,
    wakeAt: night.wakeAt,
    diaperCount: dayDiapers.length,
    wetCount: wet,
    dirtyCount: dirty,
    bothCount: both,
    wipesUsed: wipes,
    waterMl: waterMl,
    babyKg: babyWeights.isEmpty ? null : babyWeights.last.kg,
    symptomCount: [
      for (final item in symptoms)
        if (isInLocalDayRange(item.at, localDay)) item,
    ].length,
    medicationCount: [
      for (final item in medications)
        if (isInLocalDayRange(item.at, localDay)) item,
    ].length,
    cueCount: [
      for (final item in cues)
        if (isInLocalDayRange(item.dateTime, localDay)) item,
    ].length,
    noteCount: {
      for (final item in notes)
        if (isInLocalDayRange(item.date, localDay) ||
            isInLocalDayRange(item.at, localDay))
          item.id,
    }.length,
    vsYesterday: vs,
    sleepDelta: sleepDelta,
  );
}

List<Feeding> feedingsOnDay(Iterable<Feeding> feedings, DateTime day) {
  return [
    for (final feeding in feedings)
      if (isInLocalDayRange(feeding.at, day)) feeding,
  ];
}

class _NightEdges {
  const _NightEdges({this.bedtime, this.wakeAt});

  final DateTime? bedtime;
  final DateTime? wakeAt;
}

_NightEdges _nightEdges(
  Iterable<SleepSession> sleeps,
  DateTime day,
  DateTime now,
) {
  DateTime? bedtime;
  DateTime? wakeAt;
  for (final session in sleeps) {
    final end = sleepStatsEnd(session.start, session.end, now: now);
    if (end == null) continue;
    if (sleepSliceOnLocalDay(session.start, end, day) <= Duration.zero) {
      continue;
    }
    final start = session.start.toLocal();
    final endLocal = end.toLocal();
    final crosses = !isSameLocalDay(start, endLocal);
    if (isSameLocalDay(start, day) && (crosses || start.hour >= 18)) {
      if (bedtime == null || start.isAfter(bedtime)) bedtime = start;
    }
    if (isSameLocalDay(endLocal, day) && (crosses || endLocal.hour < 12)) {
      if (wakeAt == null || endLocal.isAfter(wakeAt)) wakeAt = endLocal;
    }
  }
  return _NightEdges(bedtime: bedtime, wakeAt: wakeAt);
}

DailyReportVsYesterday _compare(
  Duration sleep,
  Duration previousSleep,
  int feeds,
  int previousFeeds,
) {
  final delta = sleep - previousSleep;
  if (delta.abs() >= const Duration(minutes: 15)) {
    return delta.isNegative
        ? DailyReportVsYesterday.lessSleep
        : DailyReportVsYesterday.moreSleep;
  }
  if (feeds > previousFeeds) return DailyReportVsYesterday.moreFeeds;
  if (feeds < previousFeeds) return DailyReportVsYesterday.fewerFeeds;
  return DailyReportVsYesterday.similar;
}
