import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/period_stats.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatsCalculator.averageSleepDuration', () {
    test('empty list is zero', () {
      expect(StatsCalculator.averageSleepDuration(const []), Duration.zero);
    });

    test('single completed session is that duration', () {
      final start = DateTime(2026, 1, 1, 8);
      final sessions = [
        SleepSession(
          id: 's1',
          start: start,
          end: start.add(const Duration(hours: 2, minutes: 15)),
        ),
      ];
      expect(
        StatsCalculator.averageSleepDuration(sessions),
        const Duration(hours: 2, minutes: 15),
      );
    });

    test('averages multiple completed sessions', () {
      final day = DateTime(2026, 1, 2, 10);
      final sessions = [
        SleepSession(
          id: 's1',
          start: day,
          end: day.add(const Duration(hours: 1)),
        ),
        SleepSession(
          id: 's2',
          start: day.add(const Duration(hours: 3)),
          end: day.add(const Duration(hours: 4)),
        ),
      ];
      expect(
        StatsCalculator.averageSleepDuration(sessions),
        const Duration(hours: 1),
      );
    });
  });

  group('StatsCalculator.averageFeedingInterval', () {
    test('empty list is zero', () {
      expect(StatsCalculator.averageFeedingInterval(const []), Duration.zero);
    });

    test('single feeding is zero', () {
      final feedings = [
        Feeding(
          id: 'f1',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 600,
          at: DateTime(2026, 1, 1, 8),
        ),
      ];
      expect(StatsCalculator.averageFeedingInterval(feedings), Duration.zero);
    });

    test('averages consecutive intervals', () {
      final t0 = DateTime(2026, 1, 1, 8);
      Feeding feedingAt(String id, Duration offset) {
        return Feeding(
          id: id,
          kind: FeedingKind.bottle,
          side: BreastSide.none,
          durationSeconds: 300,
          quantityMl: 90,
          at: t0.add(offset),
        );
      }

      final feedings = [
        feedingAt('f1', Duration.zero),
        feedingAt('f2', const Duration(hours: 2)),
        feedingAt('f3', const Duration(hours: 6)),
      ];
      expect(
        StatsCalculator.averageFeedingInterval(feedings),
        const Duration(hours: 3),
      );
    });
  });

  group('StatsCalculator.babyWeightGainGramsPerDay', () {
    test('empty list is null', () {
      expect(StatsCalculator.babyWeightGainGramsPerDay(const []), isNull);
    });

    test('single point is null', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.5,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
      ];
      expect(StatsCalculator.babyWeightGainGramsPerDay(entries), isNull);
    });

    test('same-day span is null', () {
      final day = DateTime(2026, 1, 1);
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.5,
          subject: WeightSubject.baby,
          date: day,
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.6,
          subject: WeightSubject.baby,
          date: day,
        ),
      ];
      expect(StatsCalculator.babyWeightGainGramsPerDay(entries), isNull);
    });

    test('7-day +0.21kg is 30 g/day', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.50,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.71,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 8),
        ),
      ];
      expect(
        StatsCalculator.babyWeightGainGramsPerDay(entries),
        closeTo(30, 0.0001),
      );
      expect(
        StatsCalculator.babyWeightGainGramsPerWeek(entries),
        closeTo(210, 0.0001),
      );
    });

    test('ignores mother weights', () {
      final entries = [
        WeightEntry(
          id: 'm1',
          kg: 60,
          subject: WeightSubject.mother,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w1',
          kg: 3.50,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'm2',
          kg: 59,
          subject: WeightSubject.mother,
          date: DateTime(2026, 1, 8),
        ),
      ];
      expect(StatsCalculator.babyWeightGainGramsPerDay(entries), isNull);
    });
  });

  group('StatsCalculator.lastIntervalGainGramsPerDay', () {
    test('empty list is null', () {
      expect(StatsCalculator.lastIntervalGainGramsPerDay(const []), isNull);
    });

    test('single point is null', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.5,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
      ];
      expect(StatsCalculator.lastIntervalGainGramsPerDay(entries), isNull);
    });

    test('same-day last interval is null', () {
      final day = DateTime(2026, 1, 8);
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.5,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.6,
          subject: WeightSubject.baby,
          date: day,
        ),
        WeightEntry(
          id: 'w3',
          kg: 3.7,
          subject: WeightSubject.baby,
          date: day,
        ),
      ];
      expect(StatsCalculator.lastIntervalGainGramsPerDay(entries), isNull);
    });

    test('uses only the last two baby points', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.00,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.50,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 8),
        ),
        WeightEntry(
          id: 'w3',
          kg: 3.71,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 15),
        ),
      ];
      expect(
        StatsCalculator.lastIntervalGainGramsPerDay(entries),
        closeTo(30, 0.0001),
      );
      expect(
        StatsCalculator.babyWeightGainGramsPerDay(entries),
        closeTo(710 / 14, 0.0001),
      );
    });
  });

  group('StatsCalculator.medianFeedingInterval', () {
    test('empty list is zero', () {
      expect(StatsCalculator.medianFeedingInterval(const []), Duration.zero);
    });

    test('single feeding is zero', () {
      final feedings = [
        Feeding(
          id: 'f1',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 600,
          at: DateTime(2026, 1, 1, 8),
        ),
      ];
      expect(StatsCalculator.medianFeedingInterval(feedings), Duration.zero);
    });

    test('median of 2h,2h,8h is 2h while mean is 4h', () {
      final t0 = DateTime(2026, 1, 1, 8);
      Feeding feedingAt(String id, Duration offset) {
        return Feeding(
          id: id,
          kind: FeedingKind.bottle,
          side: BreastSide.none,
          durationSeconds: 300,
          quantityMl: 90,
          at: t0.add(offset),
        );
      }

      final feedings = [
        feedingAt('f1', Duration.zero),
        feedingAt('f2', const Duration(hours: 2)),
        feedingAt('f3', const Duration(hours: 4)),
        feedingAt('f4', const Duration(hours: 12)),
      ];
      expect(
        StatsCalculator.medianFeedingInterval(feedings),
        const Duration(hours: 2),
      );
      expect(
        StatsCalculator.averageFeedingInterval(feedings),
        const Duration(hours: 4),
      );
    });
  });

  group('StatsCalculator.babyWeightGainGramsPerWeek', () {
    test('empty list is null', () {
      expect(StatsCalculator.babyWeightGainGramsPerWeek(const []), isNull);
    });

    test('7-day +0.21kg is 30 g/day and 210 g/week', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.50,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.71,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 8),
        ),
      ];
      expect(
        StatsCalculator.babyWeightGainGramsPerDay(entries),
        closeTo(30, 0.0001),
      );
      expect(
        StatsCalculator.babyWeightGainGramsPerWeek(entries),
        closeTo(210, 0.0001),
      );
    });
  });

  group('StatsCalculator.babyWeightTrend', () {
    test('empty list is unknown', () {
      expect(
        StatsCalculator.babyWeightTrend(const []),
        WeightTrend.unknown,
      );
    });

    test('trend is stable when last interval equals overall', () {
      final entries = [
        WeightEntry(
          id: 'w1',
          kg: 3.50,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w2',
          kg: 3.71,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 8),
        ),
      ];
      expect(
        StatsCalculator.babyWeightTrend(entries),
        WeightTrend.stable,
      );
    });
  });

  group('StatsCalculator.motherWeightDeltaKg', () {
    test('empty list is null', () {
      expect(StatsCalculator.motherWeightDeltaKg(const []), isNull);
    });

    test('same local day is null', () {
      final day = DateTime(2026, 1, 1);
      final entries = [
        WeightEntry(
          id: 'm1',
          kg: 60,
          subject: WeightSubject.mother,
          date: day,
        ),
        WeightEntry(
          id: 'm2',
          kg: 59,
          subject: WeightSubject.mother,
          date: day,
        ),
      ];
      expect(StatsCalculator.motherWeightDeltaKg(entries), isNull);
    });

    test('last minus first mother kg', () {
      final entries = [
        WeightEntry(
          id: 'm1',
          kg: 60,
          subject: WeightSubject.mother,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'w1',
          kg: 3.5,
          subject: WeightSubject.baby,
          date: DateTime(2026, 1, 1),
        ),
        WeightEntry(
          id: 'm2',
          kg: 59,
          subject: WeightSubject.mother,
          date: DateTime(2026, 1, 8),
        ),
      ];
      expect(StatsCalculator.motherWeightDeltaKg(entries), closeTo(-1, 0.0001));
    });
  });

  group('StatsCalculator.sleepHoursByDay', () {
    test('empty sleepHoursByDay length 14 all zeros', () {
      final metrics = StatsCalculator.sleepHoursByDay(const []);
      expect(metrics, hasLength(14));
      expect(metrics.every((m) => m.value == 0), isTrue);
    });

    test('sums hours for sessions starting that local day', () {
      final now = DateTime(2026, 3, 15, 18);
      final today = DateTime(2026, 3, 15, 8);
      final sessions = [
        SleepSession(
          id: 's1',
          start: today,
          end: today.add(const Duration(hours: 1, minutes: 30)),
        ),
        SleepSession(
          id: 's2',
          start: today.add(const Duration(hours: 4)),
          end: today.add(const Duration(hours: 5)),
        ),
      ];
      final metrics = StatsCalculator.sleepHoursByDay(sessions, now: now);
      expect(metrics, hasLength(14));
      expect(metrics.first.day, DateTime(2026, 3, 2));
      expect(metrics.last.day, DateTime(2026, 3, 15));
      expect(metrics.last.value, closeTo(2.5, 0.0001));
      expect(metrics[metrics.length - 2].value, 0);
    });

    test('splits overnight sleep across local midnights', () {
      final now = DateTime(2026, 1, 13, 18);
      final sessions = [
        SleepSession(
          id: 'night',
          start: DateTime(2026, 1, 12, 22),
          end: DateTime(2026, 1, 13, 8),
        ),
      ];
      final metrics = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 7,
        now: now,
      );
      DailyMetric on(DateTime day) =>
          metrics.firstWhere((m) => isSameLocalDay(m.day, day));
      expect(on(DateTime(2026, 1, 12)).value, closeTo(2, 0.0001));
      expect(on(DateTime(2026, 1, 13)).value, closeTo(8, 0.0001));
      expect(on(DateTime(2026, 1, 11)).value, 0);
    });
  });

  group('StatsCalculator.feedingCountByDay', () {
    test('empty list is 14 zeros', () {
      final metrics = StatsCalculator.feedingCountByDay(const []);
      expect(metrics, hasLength(14));
      expect(metrics.every((m) => m.value == 0), isTrue);
    });
  });
}
