import 'package:cerebro/l10n/app_localizations_pt.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/note.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/utils/daily_report.dart';
import 'package:cerebro/utils/daily_report_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Feeding feed(String id, DateTime at) {
    return Feeding(
      id: id,
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      at: at,
    );
  }

  test('empty day has no invented numbers', () {
    final report = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      waters: const [],
      weights: const [],
    );
    expect(report.isEmpty, isTrue);
    expect(report.feedingCount, 0);
    expect(report.sleepTotal, Duration.zero);
    expect(report.diaperCount, 0);
    expect(report.waterMl, isNull);
    expect(report.babyKg, isNull);
    expect(report.vsYesterday, isNull);

    final l10n = AppLocalizationsPt();
    final text = dailyReportShareText(
      l10n: l10n,
      report: report,
      dateLabel: '15 set',
    );
    expect(text, contains('Relatório · 15 set'));
    expect(text, contains('Sem registos neste dia.'));
    expect(text, isNot(contains('mamadas')));
  });

  test('overnight sleep splits at local midnight', () {
    final sleeps = [
      SleepSession(
        id: 'night',
        start: DateTime(2026, 9, 14, 22),
        end: DateTime(2026, 9, 15, 8),
      ),
    ];
    final monday = buildDailyReport(
      day: DateTime(2026, 9, 14),
      feedings: const [],
      sleeps: sleeps,
      diapers: const [],
      waters: const [],
      weights: const [],
    );
    final tuesday = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: const [],
      sleeps: sleeps,
      diapers: const [],
      waters: const [],
      weights: const [],
      previous: monday,
    );
    expect(monday.sleepTotal, const Duration(hours: 2));
    expect(monday.bedtime, DateTime(2026, 9, 14, 22));
    expect(monday.wakeAt, isNull);
    expect(tuesday.sleepTotal, const Duration(hours: 8));
    expect(tuesday.wakeAt, DateTime(2026, 9, 15, 8));
    expect(tuesday.bedtime, isNull);
    expect(tuesday.vsYesterday, DailyReportVsYesterday.moreSleep);
  });

  test('feeding count last time and average gap', () {
    final day = DateTime(2026, 9, 15);
    final report = buildDailyReport(
      day: day,
      feedings: [
        feed('a', DateTime(2026, 9, 15, 8)),
        feed('b', DateTime(2026, 9, 15, 11)),
        feed('c', DateTime(2026, 9, 15, 14)),
      ],
      sleeps: const [],
      diapers: const [],
      waters: const [],
      weights: const [],
    );
    expect(report.feedingCount, 3);
    expect(report.lastFeedingAt, DateTime(2026, 9, 15, 14));
    expect(report.avgFeedingGap, const Duration(hours: 3));
  });

  test('diapers count types and wipesUsed', () {
    final day = DateTime(2026, 9, 15);
    final report = buildDailyReport(
      day: day,
      feedings: const [],
      sleeps: const [],
      diapers: [
        Diaper(
          id: 'w',
          kind: DiaperKind.wet,
          at: DateTime(2026, 9, 15, 9),
          wipesUsed: 1,
        ),
        Diaper(
          id: 'd',
          kind: DiaperKind.dirty,
          at: DateTime(2026, 9, 15, 12),
          wipesUsed: 3,
        ),
        Diaper(
          id: 'b',
          kind: DiaperKind.both,
          at: DateTime(2026, 9, 15, 18),
          wipesUsed: 4,
        ),
      ],
      waters: const [],
      weights: const [],
    );
    expect(report.diaperCount, 3);
    expect(report.wetCount, 1);
    expect(report.dirtyCount, 1);
    expect(report.bothCount, 1);
    expect(report.wipesUsed, 8);
  });

  test('water and weight only if logged that day', () {
    final day = DateTime(2026, 9, 15);
    final empty = buildDailyReport(
      day: day,
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      waters: [WaterEntry(id: 'w', ml: 80, at: DateTime(2026, 9, 14, 10))],
      weights: [
        WeightEntry(
          id: 'k',
          kg: 4.2,
          subject: WeightSubject.baby,
          date: DateTime(2026, 9, 14),
        ),
      ],
    );
    expect(empty.waterMl, isNull);
    expect(empty.babyKg, isNull);

    final logged = buildDailyReport(
      day: day,
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      waters: [WaterEntry(id: 'w', ml: 120, at: DateTime(2026, 9, 15, 10))],
      weights: [
        WeightEntry(
          id: 'k',
          kg: 4.25,
          subject: WeightSubject.baby,
          date: DateTime(2026, 9, 15, 9),
        ),
      ],
    );
    expect(logged.waterMl, 120);
    expect(logged.babyKg, 4.25);
  });

  test('comparison prefers sleep then feeds then similar', () {
    DailyReport day({
      required int feeds,
      required Duration sleep,
    }) {
      return DailyReport(
        day: DateTime(2026, 9, 15),
        feedingCount: feeds,
        lastFeedingAt: null,
        avgFeedingGap: null,
        sleepTotal: sleep,
        bedtime: null,
        wakeAt: null,
        diaperCount: 0,
        wetCount: 0,
        dirtyCount: 0,
        bothCount: 0,
        wipesUsed: 0,
        waterMl: null,
        babyKg: null,
        symptomCount: 0,
        medicationCount: 0,
        cueCount: 0,
        noteCount: 0,
      );
    }

    final yesterday = day(feeds: 8, sleep: const Duration(hours: 10));
    final lessSleep = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: [feed('a', DateTime(2026, 9, 15, 8))],
      sleeps: [
        SleepSession(
          id: 's',
          start: DateTime(2026, 9, 15, 0),
          end: DateTime(2026, 9, 15, 8, 50),
        ),
      ],
      diapers: const [],
      waters: const [],
      weights: const [],
      previous: yesterday,
    );
    expect(lessSleep.vsYesterday, DailyReportVsYesterday.lessSleep);
    expect(lessSleep.sleepDelta, isNotNull);

    final moreFeeds = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: [
        feed('a', DateTime(2026, 9, 15, 8)),
        feed('b', DateTime(2026, 9, 15, 12)),
      ],
      sleeps: [
        SleepSession(
          id: 's',
          start: DateTime(2026, 9, 15, 0),
          end: DateTime(2026, 9, 15, 10),
        ),
      ],
      diapers: const [],
      waters: const [],
      weights: const [],
      previous: yesterday,
    );
    expect(moreFeeds.sleepTotal, const Duration(hours: 10));
    expect(moreFeeds.vsYesterday, DailyReportVsYesterday.fewerFeeds);

    final similar = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: List.generate(
        8,
        (i) => feed('$i', DateTime(2026, 9, 15, 6 + i)),
      ),
      sleeps: [
        SleepSession(
          id: 's',
          start: DateTime(2026, 9, 15, 0),
          end: DateTime(2026, 9, 15, 10),
        ),
      ],
      diapers: const [],
      waters: const [],
      weights: const [],
      previous: yesterday,
    );
    expect(similar.vsYesterday, DailyReportVsYesterday.similar);
  });

  test('notes on that day are counted once', () {
    final report = buildDailyReport(
      day: DateTime(2026, 9, 15),
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      waters: const [],
      weights: const [],
      notes: [
        Note(
          id: 'n1',
          text: 'ok',
          date: DateTime(2026, 9, 15),
          at: DateTime(2026, 9, 15, 10),
        ),
      ],
    );
    expect(report.noteCount, 1);
    expect(report.isEmpty, isFalse);
  });
}
