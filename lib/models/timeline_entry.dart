import '../utils/date_utils.dart';
import 'diaper.dart';
import 'feeding.dart';
import 'sleep_session.dart';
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

/// Merges all five event types for [day] (local calendar), newest first.
List<TimelineEntry> timelineForLocalDay(
  DateTime day, {
  Iterable<Feeding> feedings = const [],
  Iterable<SleepSession> sleeps = const [],
  Iterable<Diaper> diapers = const [],
  Iterable<WeightEntry> weights = const [],
  Iterable<WaterEntry> waters = const [],
}) {
  final entries = <TimelineEntry>[
    for (final feeding in feedings)
      if (isSameLocalDay(feeding.at, day)) FeedingTimelineEntry(feeding),
    for (final session in sleeps)
      if (isSameLocalDay(session.start, day)) SleepTimelineEntry(session),
    for (final diaper in diapers)
      if (isSameLocalDay(diaper.at, day)) DiaperTimelineEntry(diaper),
    for (final entry in weights)
      if (isSameLocalDay(entry.date, day)) WeightTimelineEntry(entry),
    for (final entry in waters)
      if (isSameLocalDay(entry.at, day)) WaterTimelineEntry(entry),
  ];
  entries.sort((a, b) => b.at.compareTo(a.at));
  return entries;
}
