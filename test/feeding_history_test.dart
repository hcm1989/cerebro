import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/medication.dart';
import 'package:cerebro/models/mother_sleep.dart';
import 'package:cerebro/models/mother_walk.dart';
import 'package:cerebro/models/note.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/symptom.dart';
import 'package:cerebro/models/sync_meta.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/services/auth_service.dart';
import 'package:cerebro/providers/auth_provider.dart';
import 'package:cerebro/providers/diaper_provider.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/medication_provider.dart';
import 'package:cerebro/providers/mother_sleep_provider.dart';
import 'package:cerebro/providers/mother_walk_provider.dart';
import 'package:cerebro/providers/note_provider.dart';
import 'package:cerebro/providers/sleep_provider.dart';
import 'package:cerebro/providers/symptom_provider.dart';
import 'package:cerebro/providers/sync_meta_provider.dart';
import 'package:cerebro/providers/water_provider.dart';
import 'package:cerebro/providers/weight_provider.dart';
import 'package:cerebro/screens/daily_history_screen.dart';
import 'package:cerebro/widgets/compact_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('history splits feeds and the filter leaves day totals', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    final day = DateTime.now();
    final start = DateTime(day.year, day.month, day.day);
    final feedings = [
      Feeding(
        id: 'breast',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 15 * 60,
        quantityMl: 80,
        at: start.add(const Duration(hours: 8)),
      ),
      Feeding(
        id: 'bottle',
        kind: FeedingKind.bottle,
        side: BreastSide.none,
        durationSeconds: 999,
        quantityMl: 120,
        at: start.add(const Duration(hours: 10)),
      ),
    ];
    final sleeps = [
      SleepSession(
        id: 'sleep',
        start: start.add(const Duration(hours: 1)),
        end: start.add(const Duration(hours: 14, minutes: 5)),
      ),
    ];
    final waters = [
      WaterEntry(
        id: 'water',
        ml: 200,
        at: start.add(const Duration(hours: 9)),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          feedingListProvider.overrideWith(() => _Feedings(feedings)),
          sleepListProvider.overrideWith(() => _Sleeps(sleeps)),
          waterListProvider.overrideWith(() => _Waters(waters)),
          diaperListProvider.overrideWith(_NoDiapers.new),
          weightListProvider.overrideWith(_NoWeights.new),
          symptomListProvider.overrideWith(_NoSymptoms.new),
          medicationListProvider.overrideWith(_NoMedications.new),
          motherWalkListProvider.overrideWith(_NoWalks.new),
          motherSleepListProvider.overrideWith(_NoMotherSleeps.new),
          noteListProvider.overrideWith(_NoNotes.new),
          syncMetaListProvider.overrideWith(_NoSync.new),
          authSessionProvider.overrideWith(_NoAuth.new),
        ],
        child: const MaterialApp(
          locale: Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DailyHistoryScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Alimentação'), findsNothing);
    expect(find.text('Alimentações'), findsNothing);
    expect(find.text('Relatório'), findsNothing);
    expect(find.text('1 · 15 min'), findsOneWidget);
    expect(find.text('1 · 120 ml'), findsOneWidget);
    expect(find.text('Esquerdo'), findsOneWidget);
    expect(find.text('120 ml'), findsOneWidget);
    expect(find.text('Sono'), findsNWidgets(2));
    expect(find.text('13h 05m'), findsOneWidget);
    expect(find.text('13h 5m'), findsOneWidget);
    expect(find.text('13h 5...'), findsNothing);
    expect(find.text('Água'), findsNWidgets(2));
    expect(find.text('Tudo'), findsNWidgets(2));
    expect(find.text('Dentro do sono'), findsNWidgets(3));
    _expectHistoryHeaderDoesNotOverlap(tester);

    await tester.tap(find.widgetWithText(CompactChoiceChip, 'Biberão'));
    await tester.pump();

    expect(find.text('1 · 15 min'), findsOneWidget);
    expect(find.text('1 · 120 ml'), findsOneWidget);
    expect(find.text('13h 05m'), findsOneWidget);
    expect(find.text('13h 5m'), findsNothing);
    expect(find.text('Esquerdo'), findsNothing);
    expect(find.text('120 ml'), findsOneWidget);
    expect(find.text('Sono'), findsOneWidget);
    expect(find.text('Água'), findsOneWidget);
    expect(find.text('Alimentações'), findsNothing);
    expect(find.text('Dentro do sono'), findsOneWidget);
    _expectHistoryHeaderDoesNotOverlap(tester);

    await tester.tap(find.widgetWithText(CompactChoiceChip, 'Peito'));
    await tester.pump();

    expect(find.text('Esquerdo'), findsOneWidget);
    expect(find.text('120 ml'), findsNothing);
    expect(find.text('1 · 120 ml'), findsOneWidget);
    expect(find.text('1 · 15 min'), findsOneWidget);
    expect(find.text('Dentro do sono'), findsOneWidget);

    await tester.tap(find.widgetWithText(CompactChoiceChip, 'Tudo').last);
    await tester.pump();

    expect(find.text('Esquerdo'), findsOneWidget);
    expect(find.text('120 ml'), findsOneWidget);
    expect(find.text('Sono'), findsNWidgets(2));
    expect(find.text('13h 05m'), findsOneWidget);
    expect(find.text('Dentro do sono'), findsNWidgets(3));
    _expectHistoryHeaderDoesNotOverlap(tester);
    expect(tester.takeException(), isNull);
  });
}

void _expectHistoryHeaderDoesNotOverlap(WidgetTester tester) {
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
  expect(sleep.width, moreOrLessEquals(water.width, epsilon: 1));

  final sleepText = tester.getRect(find.text('13h 05m'));
  expect(sleepText.right, lessThanOrEqualTo(sleep.right + 0.5));
  expect(sleepText.bottom, lessThanOrEqualTo(sleep.bottom + 0.5));
  final paragraph = tester.renderObject<RenderParagraph>(find.text('13h 05m'));
  expect(paragraph.didExceedMaxLines, isFalse);

  final chips = tester.getRect(
    find.widgetWithText(CompactChoiceChip, 'Tudo').last,
  );
  final breastChip = tester.getRect(find.widgetWithText(CompactChoiceChip, 'Peito'));
  final bottleChip = tester.getRect(
    find.widgetWithText(CompactChoiceChip, 'Biberão'),
  );
  expect(chips.top, greaterThan(sleep.bottom));
  expect(chips.top, breastChip.top);
  expect(breastChip.top, bottleChip.top);
  expect(sleepText.bottom, lessThanOrEqualTo(chips.top));

  final listMl = tester.getRect(find.text('120 ml'));
  expect(listMl.top, greaterThanOrEqualTo(chips.bottom - 0.5));
  expect(listMl.top, greaterThan(bottle.bottom));
}

class _Feedings extends FeedingListNotifier {
  _Feedings(this.items);

  final List<Feeding> items;

  @override
  List<Feeding> build() => items;
}

class _Sleeps extends SleepListNotifier {
  _Sleeps(this.items);

  final List<SleepSession> items;

  @override
  List<SleepSession> build() => items;
}

class _Waters extends WaterListNotifier {
  _Waters(this.items);

  final List<WaterEntry> items;

  @override
  List<WaterEntry> build() => items;
}

class _NoDiapers extends DiaperListNotifier {
  @override
  List<Diaper> build() => const [];
}

class _NoWeights extends WeightListNotifier {
  @override
  List<WeightEntry> build() => const [];
}

class _NoSymptoms extends SymptomListNotifier {
  @override
  List<Symptom> build() => const [];
}

class _NoMedications extends MedicationListNotifier {
  @override
  List<Medication> build() => const [];
}

class _NoWalks extends MotherWalkListNotifier {
  @override
  List<MotherWalk> build() => const [];
}

class _NoMotherSleeps extends MotherSleepListNotifier {
  @override
  List<MotherSleep> build() => const [];
}

class _NoNotes extends NoteListNotifier {
  @override
  List<Note> build() => const [];
}

class _NoSync extends SyncMetaListNotifier {
  @override
  List<SyncMeta> build() => const [];
}

class _NoAuth extends AuthSessionNotifier {
  @override
  AuthUser? build() => null;
}
