import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/providers/daily_summary_provider.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dayA = DateTime(2026, 3, 1, 8);
  final dayB = DateTime(2026, 3, 2, 9);

  Feeding feeding(String id, DateTime at) {
    return Feeding(
      id: id,
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      at: at,
    );
  }

  group('summarizeDay', () {
    test('counts feedings for that day only', () {
      final feedings = [
        feeding('f1', DateTime(2026, 3, 1, 7)),
        feeding('f2', DateTime(2026, 3, 1, 19)),
        feeding('f3', DateTime(2026, 3, 2, 6)),
      ];

      expect(
        summarizeDay(
          day: dayA,
          feedings: feedings,
          sleeps: const [],
          diapers: const [],
          weights: const [],
          waters: const [],
        ).feedingCount,
        2,
      );
      expect(
        summarizeDay(
          day: dayB,
          feedings: feedings,
          sleeps: const [],
          diapers: const [],
          weights: const [],
          waters: const [],
        ).feedingCount,
        1,
      );
    });

    test('splits breast minutes and bottle ml without guessing kind', () {
      final summary = summarizeDay(
        day: dayA,
        feedings: [
          Feeding(
            id: 'breast',
            kind: FeedingKind.breast,
            side: BreastSide.left,
            durationSeconds: 600,
            quantityMl: 90,
            at: DateTime(2026, 3, 1, 8),
          ),
          Feeding(
            id: 'bottle',
            kind: FeedingKind.bottle,
            side: BreastSide.none,
            durationSeconds: 999,
            quantityMl: 120,
            at: DateTime(2026, 3, 1, 12),
          ),
          Feeding(
            id: 'tomorrow',
            kind: FeedingKind.bottle,
            side: BreastSide.none,
            durationSeconds: 60,
            quantityMl: 500,
            at: DateTime(2026, 3, 2, 8),
          ),
        ],
        sleeps: const [],
        diapers: const [],
        weights: const [],
        waters: const [],
      );

      expect(summary.feedingCount, 2);
      expect(summary.breastCount, 1);
      expect(summary.breastMinutes, 10);
      expect(summary.bottleCount, 1);
      expect(summary.bottleMl, 120);
      expect(summary.hasFeedingSplit, isTrue);
    });

    test('isolates sleep, diaper, and water per day', () {
      final sleeps = [
        SleepSession(
          id: 'sA',
          start: DateTime(2026, 3, 1, 10),
          end: DateTime(2026, 3, 1, 12),
        ),
        SleepSession(
          id: 'sOvernight',
          start: DateTime(2026, 3, 1, 22),
          end: DateTime(2026, 3, 2, 4),
        ),
        SleepSession(
          id: 'sB',
          start: DateTime(2026, 3, 2, 13),
          end: DateTime(2026, 3, 2, 14, 30),
        ),
      ];
      final diapers = [
        Diaper(id: 'd1', kind: DiaperKind.wet, at: DateTime(2026, 3, 1, 8)),
        Diaper(id: 'd2', kind: DiaperKind.dirty, at: DateTime(2026, 3, 1, 16)),
        Diaper(id: 'd3', kind: DiaperKind.both, at: DateTime(2026, 3, 2, 11)),
      ];
      final waters = [
        WaterEntry(id: 'w1', ml: 150, at: DateTime(2026, 3, 1, 9)),
        WaterEntry(id: 'w2', ml: 50, at: DateTime(2026, 3, 1, 18)),
        WaterEntry(id: 'w3', ml: 80, at: DateTime(2026, 3, 2, 10)),
      ];

      final summaryA = summarizeDay(
        day: dayA,
        feedings: const [],
        sleeps: sleeps,
        diapers: diapers,
        weights: const [],
        waters: waters,
      );
      final summaryB = summarizeDay(
        day: dayB,
        feedings: const [],
        sleeps: sleeps,
        diapers: diapers,
        weights: const [],
        waters: waters,
      );

      expect(summaryA.sleep, const Duration(hours: 4));
      expect(summaryA.diaperCount, 2);
      expect(summaryA.waterMl, 200);

      expect(summaryB.sleep, const Duration(hours: 5, minutes: 30));
      expect(summaryB.diaperCount, 1);
      expect(summaryB.waterMl, 80);
    });

    test('latestBabyKgOnDay is that day only when not overridden', () {
      final weights = [
        WeightEntry(
          id: 'bA',
          kg: 4.10,
          subject: WeightSubject.baby,
          date: DateTime(2026, 3, 1),
        ),
        WeightEntry(
          id: 'bB',
          kg: 4.25,
          subject: WeightSubject.baby,
          date: DateTime(2026, 3, 2),
        ),
        WeightEntry(
          id: 'mA',
          kg: 62,
          subject: WeightSubject.mother,
          date: DateTime(2026, 3, 1),
        ),
      ];

      expect(
        summarizeDay(
          day: dayA,
          feedings: const [],
          sleeps: const [],
          diapers: const [],
          weights: weights,
          waters: const [],
        ).latestBabyKg,
        4.10,
      );
      expect(
        summarizeDay(
          day: dayB,
          feedings: const [],
          sleeps: const [],
          diapers: const [],
          weights: weights,
          waters: const [],
        ).latestBabyKg,
        4.25,
      );
      expect(
        summarizeDay(
          day: DateTime(2026, 3, 3),
          feedings: const [],
          sleeps: const [],
          diapers: const [],
          weights: weights,
          waters: const [],
        ).latestBabyKg,
        isNull,
      );
    });

    test('empty day is zeros', () {
      final summary = summarizeDay(
        day: dayA,
        feedings: const [],
        sleeps: const [],
        diapers: const [],
        weights: const [],
        waters: const [],
      );
      expect(summary.feedingCount, 0);
      expect(summary.sleep, Duration.zero);
      expect(summary.diaperCount, 0);
      expect(summary.waterMl, 0);
      expect(summary.latestBabyKg, isNull);
    });

    test('utc timestamps count on the local calendar day', () {
      final local = DateTime(2026, 3, 1, 19, 30);
      final feedings = [feeding('fUtc', local.toUtc())];

      expect(
        summarizeDay(
          day: dayA,
          feedings: feedings,
          sleeps: const [],
          diapers: const [],
          weights: const [],
          waters: const [],
        ).feedingCount,
        1,
      );
      expect(
        summarizeDay(
          day: dayB,
          feedings: feedings,
          sleeps: const [],
          diapers: const [],
          weights: const [],
          waters: const [],
        ).feedingCount,
        0,
      );
    });

    test('latestBabyKg override is used when provided', () {
      final weights = [
        WeightEntry(
          id: 'bB',
          kg: 4.25,
          subject: WeightSubject.baby,
          date: DateTime(2026, 3, 2),
        ),
      ];

      expect(
        summarizeDay(
          day: dayA,
          feedings: const [],
          sleeps: const [],
          diapers: const [],
          weights: weights,
          waters: const [],
          latestBabyKg: latestBabyKgAny(weights),
        ).latestBabyKg,
        4.25,
      );
    });
  });

  group('date_utils local days', () {
    test('startOfLocalDay(now) is today at midnight', () {
      final now = DateTime.now();
      final start = startOfLocalDay(now);
      expect(isSameLocalDay(start, now), isTrue);
      expect(start.hour, 0);
      expect(start.minute, 0);
      expect(start.second, 0);
    });

    test('lastNDays keeps utc timestamps on included local days', () {
      final now = DateTime(2026, 3, 15, 12);
      final inWindow = DateTime(2026, 3, 9, 1).toUtc();
      final outWindow = DateTime(2026, 3, 8, 23);
      expect(lastNDays([inWindow], (d) => d, n: 7, now: now), [inWindow]);
      expect(lastNDays([outWindow], (d) => d, n: 7, now: now), isEmpty);
    });
  });
}
