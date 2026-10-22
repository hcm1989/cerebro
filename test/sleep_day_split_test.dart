import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/period_stats.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/providers/daily_summary_provider.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/sleep_day_split.dart';
import 'package:cerebro/utils/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('splitSleepByLocalMidnight', () {
    test('Monday 22:00 to Tuesday 08:00 is 2h then 8h', () {
      final slices = splitSleepByLocalMidnight(
        DateTime(2026, 1, 12, 22),
        DateTime(2026, 1, 13, 8),
      );
      expect(slices, hasLength(2));
      expect(slices[0].day, DateTime(2026, 1, 12));
      expect(slices[0].duration, const Duration(hours: 2));
      expect(slices[1].day, DateTime(2026, 1, 13));
      expect(slices[1].duration, const Duration(hours: 8));
    });

    test('does not assign the full duration to start or end day', () {
      final start = DateTime(2026, 1, 12, 22);
      final end = DateTime(2026, 1, 13, 8);
      final slices = splitSleepByLocalMidnight(start, end);
      final full = end.difference(start);
      expect(slices.every((s) => s.duration != full), isTrue);
      expect(
        slices.fold<Duration>(Duration.zero, (sum, s) => sum + s.duration),
        full,
      );
    });

    test('same-day nap is a single slice', () {
      final slices = splitSleepByLocalMidnight(
        DateTime(2026, 1, 13, 13),
        DateTime(2026, 1, 13, 15, 30),
      );
      expect(slices, hasLength(1));
      expect(slices.single.day, DateTime(2026, 1, 13));
      expect(slices.single.duration, const Duration(hours: 2, minutes: 30));
    });

    test('ending exactly at midnight stays on the start day', () {
      final slices = splitSleepByLocalMidnight(
        DateTime(2026, 1, 12, 22),
        DateTime(2026, 1, 13),
      );
      expect(slices, hasLength(1));
      expect(slices.single.day, DateTime(2026, 1, 12));
      expect(slices.single.duration, const Duration(hours: 2));
    });

    test('splits every local midnight across several days', () {
      final slices = splitSleepByLocalMidnight(
        DateTime(2026, 1, 9, 22),
        DateTime(2026, 1, 12, 8),
      );
      expect(slices, hasLength(4));
      expect(slices[0].duration, const Duration(hours: 2));
      expect(slices[1].duration, const Duration(hours: 24));
      expect(slices[2].duration, const Duration(hours: 24));
      expect(slices[3].duration, const Duration(hours: 8));
      expect(slices.map((s) => s.day), [
        DateTime(2026, 1, 9),
        DateTime(2026, 1, 10),
        DateTime(2026, 1, 11),
        DateTime(2026, 1, 12),
      ]);
    });

    test('empty when end is not after start', () {
      final at = DateTime(2026, 1, 12, 22);
      expect(splitSleepByLocalMidnight(at, at), isEmpty);
      expect(
        splitSleepByLocalMidnight(at, at.subtract(const Duration(hours: 1))),
        isEmpty,
      );
    });

    test('uses local calendar day for UTC timestamps', () {
      final start = DateTime(2026, 1, 12, 22).toUtc();
      final end = DateTime(2026, 1, 13, 8).toUtc();
      final slices = splitSleepByLocalMidnight(start, end);
      expect(slices, hasLength(2));
      expect(isSameLocalDay(slices[0].day, DateTime(2026, 1, 12)), isTrue);
      expect(slices[0].duration, const Duration(hours: 2));
      expect(isSameLocalDay(slices[1].day, DateTime(2026, 1, 13)), isTrue);
      expect(slices[1].duration, const Duration(hours: 8));
    });
  });

  group('in-progress and stale sleep', () {
    test('open sleep uses now as end and splits at midnight', () {
      final now = DateTime(2026, 1, 13, 8);
      final session = SleepSession(
        id: 'open',
        start: DateTime(2026, 1, 12, 22),
      );
      final slices = splitSleepSessionByLocalMidnight(session, now: now);
      expect(slices, hasLength(2));
      expect(slices[0].duration, const Duration(hours: 2));
      expect(slices[1].duration, const Duration(hours: 8));
    });

    test('in-progress longer than 16h is stale and counts as zero', () {
      final now = DateTime(2026, 1, 13, 20, 14);
      final session = SleepSession(
        id: 'forgotten',
        start: DateTime(2026, 1, 12, 22),
      );
      expect(now.difference(session.start), const Duration(hours: 22, minutes: 14));
      expect(sleepStatsEnd(session.start, session.end, now: now), isNull);
      expect(splitSleepSessionByLocalMidnight(session, now: now), isEmpty);
      expect(
        sleepTotalOnLocalDay([session], DateTime(2026, 1, 12), now: now),
        Duration.zero,
      );
      expect(
        sleepTotalOnLocalDay([session], DateTime(2026, 1, 13), now: now),
        Duration.zero,
      );
    });

    test('in-progress at exactly 16h still counts', () {
      final start = DateTime(2026, 1, 13, 2);
      final now = start.add(staleInProgressSleep);
      final session = SleepSession(id: 'open', start: start);
      expect(
        sleepTotalOnLocalDay([session], start, now: now),
        staleInProgressSleep,
      );
    });
  });

  group('daily totals and chart hours', () {
    test('weekly chart uses split totals and no bar exceeds 24h', () {
      final now = DateTime(2026, 1, 13, 18);
      final sessions = [
        SleepSession(
          id: 'night',
          start: DateTime(2026, 1, 12, 22),
          end: DateTime(2026, 1, 13, 8),
        ),
        SleepSession(
          id: 'nap',
          start: DateTime(2026, 1, 13, 13),
          end: DateTime(2026, 1, 13, 15),
        ),
        SleepSession(
          id: 'overlap-a',
          start: DateTime(2026, 1, 11),
          end: DateTime(2026, 1, 12),
        ),
        SleepSession(
          id: 'overlap-b',
          start: DateTime(2026, 1, 11),
          end: DateTime(2026, 1, 12),
        ),
      ];
      final metrics = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 7,
        now: now,
      );
      expect(metrics, hasLength(7));
      DailyMetric on(int day) => metrics.firstWhere(
        (m) => isSameLocalDay(m.day, DateTime(2026, 1, day)),
      );
      expect(on(12).value, closeTo(2, 0.0001));
      expect(on(13).value, closeTo(10, 0.0001));
      expect(on(11).value, 24);
      expect(metrics.every((m) => m.value <= 24), isTrue);
    });

    test('open sleep from days ago does not add 22h to one bar', () {
      final now = DateTime(2026, 1, 13, 20, 14);
      final sessions = [
        SleepSession(id: 'stale', start: DateTime(2026, 1, 12, 22)),
      ];
      final metrics = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 7,
        now: now,
      );
      expect(metrics.every((m) => m.value == 0), isTrue);
    });

    test('same split for a single day window', () {
      final now = DateTime(2026, 1, 13, 18);
      final sessions = [
        SleepSession(
          id: 'night',
          start: DateTime(2026, 1, 12, 22),
          end: DateTime(2026, 1, 13, 8),
        ),
      ];
      final today = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 1,
        now: now,
      );
      expect(today, hasLength(1));
      expect(today.single.value, closeTo(8, 0.0001));
    });

    test('daily weekly monthly windows use the same midnight split', () {
      final now = DateTime(2026, 1, 13, 18);
      final sessions = [
        SleepSession(
          id: 'night',
          start: DateTime(2026, 1, 12, 22),
          end: DateTime(2026, 1, 13, 8),
        ),
      ];
      Duration sleepOn(DateTime day) {
        return summarizeDay(
          day: day,
          feedings: const [],
          sleeps: sessions,
          diapers: const [],
          weights: const [],
          waters: const [],
          now: now,
        ).sleep;
      }

      expect(sleepOn(DateTime(2026, 1, 12)), const Duration(hours: 2));
      expect(sleepOn(DateTime(2026, 1, 13)), const Duration(hours: 8));

      var weekTotal = Duration.zero;
      for (var i = 6; i >= 0; i--) {
        weekTotal += sleepOn(DateTime(2026, 1, 13).subtract(Duration(days: i)));
      }
      expect(weekTotal, const Duration(hours: 10));

      final weekHours = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 7,
        now: now,
      ).fold<double>(0, (sum, m) => sum + m.value);
      final monthHours = StatsCalculator.sleepHoursByDay(
        sessions,
        days: 30,
        now: now,
      ).fold<double>(0, (sum, m) => sum + m.value);
      expect(weekHours, closeTo(10, 0.0001));
      expect(monthHours, closeTo(10, 0.0001));
    });

    test('feeding events stay on the day they occurred', () {
      final now = DateTime(2026, 1, 13, 18);
      final feedings = [
        Feeding(
          id: 'mon',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 600,
          at: DateTime(2026, 1, 12, 23, 30),
        ),
        Feeding(
          id: 'tue',
          kind: FeedingKind.bottle,
          side: BreastSide.none,
          durationSeconds: 300,
          quantityMl: 90,
          at: DateTime(2026, 1, 13, 2),
        ),
      ];
      final metrics = StatsCalculator.feedingCountByDay(
        feedings,
        days: 7,
        now: now,
      );
      DailyMetric on(int day) => metrics.firstWhere(
        (m) => isSameLocalDay(m.day, DateTime(2026, 1, day)),
      );
      expect(on(12).value, 1);
      expect(on(13).value, 1);
    });
  });
}
