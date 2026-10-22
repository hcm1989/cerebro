import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/daily_summary.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/screens/diaper_form_screen.dart';
import 'package:cerebro/screens/feeding_form_screen.dart';
import 'package:cerebro/screens/sleep_form_screen.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/day_entries.dart';
import 'package:cerebro/widgets/compact_ui.dart';
import 'package:cerebro/widgets/daily_summary_card.dart';
import 'package:cerebro/widgets/day_entries_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_ui_');
    await HiveService.initForTest(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  testWidgets('feeding form fits a 360px phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FeedingFormScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Peito'), findsOneWidget);
    expect(find.text('Biberão'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(find.text('Esquerdo'), findsOneWidget);
    await tester.tap(find.text('Biberão'));
    await tester.pump();
    expect(find.text('Esquerdo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sleep form compact chrome fits a 360px phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SleepFormScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(find.text('A dormir'), findsOneWidget);
    expect(find.text('Acordou'), findsOneWidget);
    expect(find.text('Bebé'), findsOneWidget);
    await tester.tap(find.text('Acordou'));
    await tester.pump();
    expect(find.textContaining('min'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('diaper form uses chips not stacked buttons', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DiaperFormScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Molhada'), findsOneWidget);
    expect(find.text('Suja'), findsOneWidget);
    expect(find.text('Ambos'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history summary is four numbers', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DailySummaryCard(
            summary: DailySummary(
              feedingCount: 2,
              sleep: Duration(hours: 2),
              diaperCount: 1,
              waterMl: 120,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('2h 00m'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Hoje'), findsNothing);
    expect(find.text('Alimentações'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history summary shows breast and bottle when recorded', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DailySummaryCard(
            summary: DailySummary(
              feedingCount: 3,
              sleep: const Duration(hours: 13, minutes: 5),
              diaperCount: 1,
              waterMl: 120,
              breastCount: 2,
              breastDurationSeconds: 25 * 60,
              bottleCount: 1,
              bottleMl: 180,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Alimentações'), findsNothing);
    expect(find.text('Peito'), findsOneWidget);
    expect(find.text('2 · 25 min'), findsOneWidget);
    expect(find.text('Biberão'), findsOneWidget);
    expect(find.text('1 · 180 ml'), findsOneWidget);
    expect(find.text('Sono'), findsOneWidget);
    expect(find.text('13h 05m'), findsOneWidget);
    expect(find.text('13h 5...'), findsNothing);
    final sleepText = tester.renderObject<RenderParagraph>(find.text('13h 05m'));
    expect(sleepText.didExceedMaxLines, isFalse);
    final breast = tester.getRect(find.widgetWithText(MetricChip, 'Peito'));
    final bottle = tester.getRect(find.widgetWithText(MetricChip, 'Biberão'));
    expect(breast.top, bottle.top);
    expect(breast.height, bottle.height);
    expect(breast.width, moreOrLessEquals(bottle.width, epsilon: 1));
    expect(breast.right, lessThan(bottle.left));
    final sleep = tester.getRect(find.widgetWithText(MetricChip, 'Sono'));
    final diapers = tester.getRect(find.widgetWithText(MetricChip, 'Fraldas'));
    final water = tester.getRect(find.widgetWithText(MetricChip, 'Água'));
    expect(sleep.top, greaterThan(breast.bottom));
    expect(sleep.top, diapers.top);
    expect(diapers.top, water.top);
    expect(sleep.height, diapers.height);
    expect(sleep.width, moreOrLessEquals(diapers.width, epsilon: 1));
    expect(diapers.width, moreOrLessEquals(water.width, epsilon: 1));
    final sleepLabel = tester.getRect(find.text('13h 05m'));
    expect(sleepLabel.left, greaterThanOrEqualTo(sleep.left));
    expect(sleepLabel.right, lessThanOrEqualTo(sleep.right));
    expect(find.text('Fraldas'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Água'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Wednesday snapshot excludes Thursday entries', () {
    final wednesday = DateTime(2026, 8, 26, 10);
    expect(wednesday.weekday, DateTime.wednesday);
    final thursday = DateTime(2026, 8, 27, 10);
    final snapshot = snapshotForLocalDay(
      day: wednesday,
      feedings: [
        Feeding(
          id: 'wed-f',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 600,
          at: wednesday,
        ),
        Feeding(
          id: 'thu-f',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 900,
          at: thursday,
        ),
      ],
      sleeps: [
        SleepSession(
          id: 'wed-s',
          start: DateTime(2026, 8, 26, 7),
          end: wednesday,
        ),
        SleepSession(
          id: 'thu-s',
          start: thursday,
          end: thursday.add(const Duration(hours: 5)),
        ),
      ],
      diapers: [
        Diaper(id: 'thu-d', kind: DiaperKind.wet, at: thursday),
      ],
      waters: [
        WaterEntry(id: 'wed-w', ml: 80, at: wednesday),
        WaterEntry(id: 'thu-w', ml: 500, at: thursday),
      ],
    );
    expect(snapshot.feedingCount, 1);
    expect(snapshot.sleepTotal, const Duration(hours: 3));
    expect(snapshot.diaperCount, 0);
    expect(snapshot.waterMl, 80);
    expect(snapshot.avgSleepDuration, const Duration(hours: 3));
    expect(snapshot.avgFeedingInterval, isNull);
  });

  testWidgets('empty day sheet shows Sem dados', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DayEntriesSheet(day: DateTime(2026, 8, 26)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Sem dados'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
