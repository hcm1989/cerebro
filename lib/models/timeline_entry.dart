import '../utils/date_utils.dart';
import 'creche_intake.dart';
import 'diaper.dart';
import 'feeding.dart';
import 'medication.dart';
import 'mother_sleep.dart';
import 'mother_walk.dart';
import 'sleep_session.dart';
import 'solid_food.dart';
import 'symptom.dart';
import 'water_entry.dart';
import 'weight_entry.dart';

sealed class TimelineEntry {
  const TimelineEntry();

  DateTime get at;
}

final class FeedingTimelineEntry extends TimelineEntry {
  const FeedingTimelineEntry(this.feeding);

  final Feeding feeding;

  @override
  DateTime get at => feeding.at;
}

final class SleepTimelineEntry extends TimelineEntry {
  const SleepTimelineEntry(this.session);

  final SleepSession session;

  @override
  DateTime get at => session.start;
}

final class DiaperTimelineEntry extends TimelineEntry {
  const DiaperTimelineEntry(this.diaper);

  final Diaper diaper;

  @override
  DateTime get at => diaper.at;
}

final class WeightTimelineEntry extends TimelineEntry {
  const WeightTimelineEntry(this.entry);

  final WeightEntry entry;

  @override
  DateTime get at => entry.date;
}

final class WaterTimelineEntry extends TimelineEntry {
  const WaterTimelineEntry(this.entry);

  final WaterEntry entry;

  @override
  DateTime get at => entry.at;
}

final class SymptomTimelineEntry extends TimelineEntry {
  const SymptomTimelineEntry(this.symptom);

  final Symptom symptom;

  @override
  DateTime get at => symptom.at;
}

final class MedicationTimelineEntry extends TimelineEntry {
  const MedicationTimelineEntry(this.medication);

  final Medication medication;

  @override
  DateTime get at => medication.at;
}

final class MotherWalkTimelineEntry extends TimelineEntry {
  const MotherWalkTimelineEntry(this.walk);

  final MotherWalk walk;

  @override
  DateTime get at => walk.startedAt;
}

final class MotherSleepTimelineEntry extends TimelineEntry {
  const MotherSleepTimelineEntry(this.session);

  final MotherSleep session;

  @override
  DateTime get at => session.startAt;
}

final class SolidFoodTimelineEntry extends TimelineEntry {
  const SolidFoodTimelineEntry(this.food);

  final SolidFood food;

  @override
  DateTime get at => food.at;
}

final class CrecheIntakeTimelineEntry extends TimelineEntry {
  const CrecheIntakeTimelineEntry(this.intake);

  final CrecheIntake intake;

  @override
  DateTime get at {
    if (isSameLocalDay(intake.lastFeedAt, intake.day)) return intake.lastFeedAt;
    final day = intake.day.toLocal();
    return DateTime(day.year, day.month, day.day, 8);
  }
}

/// Merges logged events for [day] (local calendar), newest first.
List<TimelineEntry> timelineForLocalDay(
  DateTime day, {
  Iterable<Feeding> feedings = const [],
  Iterable<SleepSession> sleeps = const [],
  Iterable<Diaper> diapers = const [],
  Iterable<WeightEntry> weights = const [],
  Iterable<WaterEntry> waters = const [],
  Iterable<Symptom> symptoms = const [],
  Iterable<Medication> medications = const [],
  Iterable<MotherWalk> walks = const [],
  Iterable<MotherSleep> motherSleeps = const [],
  Iterable<SolidFood> solids = const [],
  Iterable<CrecheIntake> intakes = const [],
}) {
  final entries = <TimelineEntry>[
    for (final feeding in feedings)
      if (isInLocalDayRange(feeding.at, day)) FeedingTimelineEntry(feeding),
    for (final session in sleeps)
      if (isInLocalDayRange(session.start, day)) SleepTimelineEntry(session),
    for (final diaper in diapers)
      if (isInLocalDayRange(diaper.at, day)) DiaperTimelineEntry(diaper),
    for (final entry in weights)
      if (isInLocalDayRange(entry.date, day)) WeightTimelineEntry(entry),
    for (final entry in waters)
      if (isInLocalDayRange(entry.at, day)) WaterTimelineEntry(entry),
    for (final symptom in symptoms)
      if (isInLocalDayRange(symptom.at, day)) SymptomTimelineEntry(symptom),
    for (final medication in medications)
      if (isInLocalDayRange(medication.at, day))
        MedicationTimelineEntry(medication),
    for (final walk in walks)
      if (isInLocalDayRange(walk.startedAt, day)) MotherWalkTimelineEntry(walk),
    for (final session in motherSleeps)
      if (isInLocalDayRange(session.startAt, day))
        MotherSleepTimelineEntry(session),
    for (final food in solids)
      if (isInLocalDayRange(food.at, day)) SolidFoodTimelineEntry(food),
    for (final intake in intakes)
      if (isInLocalDayRange(intake.day, day)) CrecheIntakeTimelineEntry(intake),
  ];
  entries.sort((a, b) => b.at.compareTo(a.at));
  return entries;
}
