import 'package:cerebro/l10n/app_localizations_pt.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/services/notification_service.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/weekly_report.dart';
import 'package:cerebro/utils/weekly_report_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime(2026, 9, 14);

  Feeding feed(String id, DateTime at) {
    return Feeding(
      id: id,
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      at: at,
    );
  }

  test('week starts Monday and includes Sunday 23:59', () {
    expect(startOfLocalWeek(DateTime(2026, 9, 16)), monday);
    expect(startOfLocalWeek(monday), monday);
    expect(isInLocalWeek(DateTime(2026, 9, 20, 23, 59), monday), isTrue);
    expect(isInLocalWeek(DateTime(2026, 9, 21), monday), isFalse);
    expect(isInLocalWeek(DateTime(2026, 9, 13, 23, 59), monday), isFalse);
  });

  test('empty week has no invented numbers', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      weights: const [],
    );
    expect(report.isEmpty, isTrue);
    expect(report.feedingCount, 0);
    expect(report.sleepTotal, Duration.zero);
    expect(report.diaperCount, 0);
    expect(report.lastWeightKg, isNull);

    final l10n = AppLocalizationsPt();
    final text = weeklyReportShareText(
      l10n: l10n,
      report: report,
      rangeLabel: '14–20 set',
    );
    expect(text, contains('Relatório semanal · 14–20 set'));
    expect(text, contains('Ainda não há dados nesta semana'));
    expect(text, isNot(contains('mamadas')));
  });

  test('overnight sleep splits at local midnight inside the week', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: const [],
      sleeps: [
        SleepSession(
          id: 'night',
          start: DateTime(2026, 9, 14, 22),
          end: DateTime(2026, 9, 15, 8),
        ),
      ],
      diapers: const [],
      weights: const [],
    );
    expect(report.sleepByDay[0], const Duration(hours: 2));
    expect(report.sleepByDay[1], const Duration(hours: 8));
    expect(report.sleepTotal, const Duration(hours: 10));
  });

  test('summary highlights shortest sleep and busiest feeding day', () {
    final sleeps = [
      for (var i = 0; i < 7; i++)
        SleepSession(
          id: 's$i',
          start: addLocalDays(monday, i).add(const Duration(hours: 8)),
          end: addLocalDays(monday, i).add(
            Duration(hours: i == 1 ? 12 : 16),
          ),
        ),
    ];
    final feedings = [
      for (var i = 0; i < 11; i++)
        feed('sat$i', DateTime(2026, 9, 19, 8 + i)),
      feed('mon', DateTime(2026, 9, 14, 10)),
    ];
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: feedings,
      sleeps: sleeps,
      diapers: [
        Diaper(
          id: 'd1',
          kind: DiaperKind.wet,
          at: DateTime(2026, 9, 16, 9),
          wipesUsed: 1,
        ),
        Diaper(
          id: 'd2',
          kind: DiaperKind.both,
          at: DateTime(2026, 9, 17, 9),
          wipesUsed: 4,
        ),
      ],
      weights: const [],
    );
    expect(report.shortSleepWeekday, DateTime.tuesday);
    expect(report.mostFeedsWeekday, DateTime.saturday);
    expect(report.mostFeedsCount, 11);
    expect(report.feedingCount, 12);
    expect(report.wetCount, 1);
    expect(report.bothCount, 1);
    expect(report.wipesUsed, 5);

    final l10n = AppLocalizationsPt();
    final line = weeklySummaryLine(l10n, report);
    expect(line, contains('Sono mais curto à terça.'));
    expect(line, contains('11 mamas no sábado.'));
  });

  test('weight delta vs previous week last weigh-in', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      weights: [
        WeightEntry(
          id: 'prev',
          kg: 4.0,
          subject: WeightSubject.baby,
          date: DateTime(2026, 9, 10),
        ),
        WeightEntry(
          id: 'now',
          kg: 4.15,
          subject: WeightSubject.baby,
          date: DateTime(2026, 9, 16),
        ),
        WeightEntry(
          id: 'mom',
          kg: 62,
          subject: WeightSubject.mother,
          date: DateTime(2026, 9, 16),
        ),
      ],
    );
    expect(report.lastWeightKg, 4.15);
    expect(report.weightDeltaKg, closeTo(0.15, 0.0001));
  });

  test('does not mix another baby when lists are already scoped', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: [feed('b1', DateTime(2026, 9, 15, 8))],
      sleeps: const [],
      diapers: const [],
      weights: const [],
    );
    expect(report.feedingCount, 1);
    expect(report.mostFeedsCount, 1);
  });

  test('stock remaining is copied when inventory exists', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: const [],
      sleeps: const [],
      diapers: const [],
      weights: const [],
      inventory: [
        InventoryItem(
          id: 'diaper',
          kind: InventoryKind.diaper,
          quantity: 18,
          lowThreshold: 12,
          updatedAt: DateTime(2026, 9, 18),
        ),
        InventoryItem(
          id: 'wipes',
          kind: InventoryKind.wipes,
          quantity: 40,
          lowThreshold: 20,
          updatedAt: DateTime(2026, 9, 18),
        ),
      ],
    );
    expect(report.isEmpty, isTrue);
    expect(report.diapersRemaining, 18);
    expect(report.wipesRemaining, 40);
  });

  test('share text includes totals and omits medical advice', () {
    final report = buildWeeklyReport(
      weekStart: monday,
      feedings: [feed('f1', DateTime(2026, 9, 15, 8))],
      sleeps: [
        SleepSession(
          id: 's',
          start: DateTime(2026, 9, 15, 10),
          end: DateTime(2026, 9, 15, 12),
        ),
      ],
      diapers: const [],
      weights: const [],
    );
    final text = weeklyReportShareText(
      l10n: AppLocalizationsPt(),
      report: report,
      rangeLabel: '14–20 set',
    );
    expect(text, contains('Alimentação'));
    expect(text, contains('Sono'));
    expect(text, contains('mamadas'));
    expect(text, isNot(contains('aconselhamento médico')));
  });

  test('Monday 09:00 is next week when already past 09:00 Monday', () {
    final now = DateTime(2026, 9, 14, 10);
    final next = nextWeekdayTime(
      now,
      weekday: DateTime.monday,
      hour: 9,
      minute: 0,
    );
    expect(next, DateTime(2026, 9, 21, 9));
    expect(
      nextWeekdayTime(
        DateTime(2026, 9, 14, 8),
        weekday: DateTime.monday,
        hour: 9,
        minute: 0,
      ),
      DateTime(2026, 9, 14, 9),
    );
  });

  test('weekly report notification id does not collide', () {
    expect(
      NotificationService.weeklyReportNotificationId,
      isNot(NotificationService.feedingNotificationId),
    );
    expect(
      NotificationService.weeklyReportNotificationId,
      isNot(NotificationService.weighNotificationId),
    );
  });
}
