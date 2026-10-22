import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/day_entries.dart';
import 'package:cerebro/utils/sleep_day_split.dart';
import 'package:cerebro/utils/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Feeding feeding(String id, DateTime at, {int seconds = 600, int? ml}) {
    return Feeding(
      id: id,
      kind: ml == null ? FeedingKind.breast : FeedingKind.bottle,
      side: BreastSide.left,
      durationSeconds: seconds,
      quantityMl: ml,
      at: at,
    );
  }

  SleepSession sleep(String id, DateTime start, Duration length) {
    return SleepSession(id: id, start: start, end: start.add(length));
  }

  test('sleepsOnLocalDay is only that day and total matches chart hours', () {
    final wednesday = DateTime(2026, 8, 26, 10);
    final thursday = DateTime(2026, 8, 27, 2);
    final sleeps = [
      sleep('wed-1', wednesday, const Duration(hours: 2)),
      sleep('wed-2', DateTime(2026, 8, 26, 15), const Duration(hours: 1)),
      sleep('thu', thursday, const Duration(hours: 3)),
    ];
    final onWed = sleepsOnLocalDay(sleeps, wednesday);
    expect(onWed.map((s) => s.id).toSet(), {'wed-1', 'wed-2'});
    expect(sleepTotalOnLocalDay(sleeps, wednesday), const Duration(hours: 3));

    final metrics = StatsCalculator.sleepHoursByDay(
      sleeps,
      days: 7,
      now: DateTime(2026, 8, 27, 18),
    );
    final wedMetric = metrics.firstWhere(
      (m) => isSameLocalDay(m.day, wednesday),
    );
    expect(wedMetric.value, closeTo(3, 0.0001));
  });

  test('Tuesday snapshot totals and averages are that day only', () {
    final tuesday = DateTime(2026, 8, 25, 8);
    final wednesday = DateTime(2026, 8, 26, 9);
    final snapshot = snapshotForLocalDay(
      day: tuesday,
      feedings: [
        feeding('t1', tuesday, seconds: 600),
        feeding('t2', DateTime(2026, 8, 25, 11), seconds: 1200),
        feeding('w', wednesday, seconds: 300),
      ],
      sleeps: [
        sleep('s-tue', DateTime(2026, 8, 25, 1), const Duration(hours: 2)),
        sleep('s-tue-2', DateTime(2026, 8, 25, 14), const Duration(hours: 1)),
        sleep('s-wed', wednesday, const Duration(hours: 5)),
      ],
      diapers: [
        Diaper(id: 'd1', kind: DiaperKind.wet, at: DateTime(2026, 8, 25, 10)),
        Diaper(id: 'd2', kind: DiaperKind.dirty, at: DateTime(2026, 8, 25, 16)),
        Diaper(id: 'd3', kind: DiaperKind.wet, at: wednesday),
      ],
      waters: [
        WaterEntry(id: 'w1', ml: 120, at: DateTime(2026, 8, 25, 9)),
        WaterEntry(id: 'w2', ml: 80, at: DateTime(2026, 8, 25, 15)),
        WaterEntry(id: 'w3', ml: 500, at: wednesday),
      ],
    );

    expect(snapshot.feedingCount, 2);
    expect(snapshot.sleepTotal, const Duration(hours: 3));
    expect(snapshot.diaperCount, 2);
    expect(snapshot.waterMl, 200);
    expect(snapshot.avgSleepDuration, const Duration(minutes: 90));
    expect(snapshot.avgFeedingInterval, const Duration(hours: 3));
    expect(snapshot.avgFeedingDuration, const Duration(seconds: 900));
    expect(snapshot.isEmpty, isFalse);

    final metrics = StatsCalculator.feedingCountByDay(
      snapshot.feedings,
      days: 7,
      now: DateTime(2026, 8, 26, 18),
    );
    final tueMetric = metrics.firstWhere((m) => isSameLocalDay(m.day, tuesday));
    expect(tueMetric.value, 2);
  });

  test('averages are null when there is not enough data', () {
    final day = DateTime(2026, 8, 25);
    final oneFeeding = snapshotForLocalDay(
      day: day,
      feedings: [feeding('only', DateTime(2026, 8, 25, 10))],
      sleeps: const [],
      diapers: const [],
      waters: const [],
    );
    expect(oneFeeding.avgSleepDuration, isNull);
    expect(oneFeeding.avgFeedingInterval, isNull);
    expect(oneFeeding.avgFeedingDuration, const Duration(seconds: 600));
    expect(oneFeeding.avgFeedingQuantityMl, isNull);
  });

  test('a day with no entries is empty with zero totals', () {
    final snapshot = snapshotForLocalDay(
      day: DateTime(2026, 8, 25),
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      waters: const [],
    );
    expect(snapshot.isEmpty, isTrue);
    expect(snapshot.feedingCount, 0);
    expect(snapshot.sleepTotal, Duration.zero);
    expect(snapshot.diaperCount, 0);
    expect(snapshot.waterMl, 0);
    expect(snapshot.avgSleepDuration, isNull);
    expect(snapshot.avgFeedingInterval, isNull);
  });

  test('overnight sleep is listed on both days with slice totals', () {
    final monday = DateTime(2026, 1, 12);
    final tuesday = DateTime(2026, 1, 13);
    final sleeps = [
      SleepSession(
        id: 'night',
        start: DateTime(2026, 1, 12, 22),
        end: DateTime(2026, 1, 13, 8),
      ),
    ];

    final mon = snapshotForLocalDay(
      day: monday,
      feedings: const [],
      sleeps: sleeps,
      diapers: const [],
      waters: const [],
    );
    final tue = snapshotForLocalDay(
      day: tuesday,
      feedings: const [],
      sleeps: sleeps,
      diapers: const [],
      waters: const [],
    );

    expect(mon.sleeps.single.id, 'night');
    expect(mon.sleepTotal, const Duration(hours: 2));
    expect(tue.sleeps.single.id, 'night');
    expect(tue.sleepTotal, const Duration(hours: 8));
  });
}
