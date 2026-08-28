import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/sleep_session.dart';
import '../models/water_entry.dart';
import 'date_utils.dart';
import 'stats_calculator.dart';

class DaySnapshot {
  const DaySnapshot({
    required this.feedings,
    required this.sleeps,
    required this.diapers,
    required this.waters,
  });

  final List<Feeding> feedings;
  final List<SleepSession> sleeps;
  final List<Diaper> diapers;
  final List<WaterEntry> waters;

  int get feedingCount => feedings.length;

  Duration get sleepTotal {
    var total = Duration.zero;
    for (final session in sleeps) {
      total += session.duration;
    }
    return total;
  }

  int get diaperCount => diapers.length;

  int get waterMl {
    var ml = 0;
    for (final entry in waters) {
      ml += entry.ml;
    }
    return ml;
  }

  bool get isEmpty =>
      feedings.isEmpty &&
      sleeps.isEmpty &&
      diapers.isEmpty &&
      waters.isEmpty;

  Duration? get avgSleepDuration {
    if (sleeps.isEmpty) return null;
    return StatsCalculator.averageSleepDuration(sleeps);
  }

  Duration? get avgFeedingInterval {
    if (feedings.length < 2) return null;
    return StatsCalculator.averageFeedingInterval(feedings);
  }

  Duration? get avgFeedingDuration {
    if (feedings.isEmpty) return null;
    var seconds = 0;
    for (final feeding in feedings) {
      seconds += feeding.durationSeconds;
    }
    return Duration(seconds: seconds ~/ feedings.length);
  }

  int? get avgFeedingQuantityMl {
    var sum = 0;
    var count = 0;
    for (final feeding in feedings) {
      final ml = feeding.quantityMl;
      if (ml == null) continue;
      sum += ml;
      count++;
    }
    if (count == 0) return null;
    return sum ~/ count;
  }
}

List<Feeding> feedingsOnLocalDay(
  Iterable<Feeding> feedings,
  DateTime day,
) {
  final items = [
    for (final feeding in feedings)
      if (isInLocalDayRange(feeding.at, day)) feeding,
  ];
  items.sort((a, b) => b.at.compareTo(a.at));
  return items;
}

List<SleepSession> sleepsOnLocalDay(
  Iterable<SleepSession> sleeps,
  DateTime day,
) {
  final items = [
    for (final session in sleeps)
      if (isInLocalDayRange(session.start, day)) session,
  ];
  items.sort((a, b) => b.start.compareTo(a.start));
  return items;
}

List<Diaper> diapersOnLocalDay(Iterable<Diaper> diapers, DateTime day) {
  final items = [
    for (final diaper in diapers)
      if (isInLocalDayRange(diaper.at, day)) diaper,
  ];
  items.sort((a, b) => b.at.compareTo(a.at));
  return items;
}

List<WaterEntry> watersOnLocalDay(Iterable<WaterEntry> waters, DateTime day) {
  final items = [
    for (final entry in waters)
      if (isInLocalDayRange(entry.at, day)) entry,
  ];
  items.sort((a, b) => b.at.compareTo(a.at));
  return items;
}

Duration sleepTotalOnLocalDay(Iterable<SleepSession> sleeps) {
  var total = Duration.zero;
  for (final session in sleeps) {
    total += session.duration;
  }
  return total;
}

DaySnapshot snapshotForLocalDay({
  required DateTime day,
  required Iterable<Feeding> feedings,
  required Iterable<SleepSession> sleeps,
  required Iterable<Diaper> diapers,
  required Iterable<WaterEntry> waters,
}) {
  return DaySnapshot(
    feedings: feedingsOnLocalDay(feedings, day),
    sleeps: sleepsOnLocalDay(sleeps, day),
    diapers: diapersOnLocalDay(diapers, day),
    waters: watersOnLocalDay(waters, day),
  );
}
