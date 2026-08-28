import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_summary.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/sleep_session.dart';
import '../models/water_entry.dart';
import '../models/weight_entry.dart';
import '../utils/date_utils.dart';
import 'diaper_provider.dart';
import 'feeding_provider.dart';
import 'sleep_provider.dart';
import 'water_provider.dart';
import 'weight_provider.dart';

bool _isOnLocalDay(DateTime timestamp, DateTime day) {
  return isSameLocalDay(timestamp.toLocal(), day.toLocal());
}

DailySummary summarizeDay({
  required DateTime day,
  required List<Feeding> feedings,
  required List<SleepSession> sleeps,
  required List<Diaper> diapers,
  required List<WeightEntry> weights,
  required List<WaterEntry> waters,
  double? latestBabyKg,
}) {
  final localDay = startOfLocalDay(day.toLocal());
  var sleep = Duration.zero;
  for (final session in sleeps) {
    if (_isOnLocalDay(session.start, localDay)) {
      sleep += session.duration;
    }
  }
  var waterMl = 0;
  for (final entry in waters) {
    if (_isOnLocalDay(entry.at, localDay)) {
      waterMl += entry.ml;
    }
  }
  return DailySummary(
    feedingCount: feedings.where((f) => _isOnLocalDay(f.at, localDay)).length,
    sleep: sleep,
    diaperCount: diapers.where((d) => _isOnLocalDay(d.at, localDay)).length,
    waterMl: waterMl,
    latestBabyKg: latestBabyKg ?? latestBabyKgOnDay(weights, localDay),
  );
}

double? latestBabyKgAny(List<WeightEntry> weights) {
  final baby = [
    for (final entry in weights)
      if (entry.subject == WeightSubject.baby) entry,
  ]..sort((a, b) => a.date.compareTo(b.date));
  if (baby.isEmpty) return null;
  return baby.last.kg;
}

double? latestBabyKgOnDay(List<WeightEntry> weights, DateTime day) {
  final baby = [
    for (final entry in weights)
      if (entry.subject == WeightSubject.baby &&
          _isOnLocalDay(entry.date, day))
        entry,
  ]..sort((a, b) => a.date.compareTo(b.date));
  if (baby.isEmpty) return null;
  return baby.last.kg;
}

final dailySummaryProvider = Provider<DailySummary>((ref) {
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  final diapers = ref.watch(diaperListProvider);
  final weights = ref.watch(weightListProvider);
  final waters = ref.watch(waterListProvider);
  return summarizeDay(
    day: startOfLocalDay(DateTime.now()),
    feedings: feedings,
    sleeps: sleeps,
    diapers: diapers,
    weights: weights,
    waters: waters,
    latestBabyKg: latestBabyKgAny(weights),
  );
});

final dailySummaryForDayProvider =
    Provider.family<DailySummary, DateTime>((ref, day) {
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  final diapers = ref.watch(diaperListProvider);
  final weights = ref.watch(weightListProvider);
  final waters = ref.watch(waterListProvider);
  return summarizeDay(
    day: startOfLocalDay(day.toLocal()),
    feedings: feedings,
    sleeps: sleeps,
    diapers: diapers,
    weights: weights,
    waters: waters,
  );
});
