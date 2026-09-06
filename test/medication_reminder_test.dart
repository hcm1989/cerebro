import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/medication.dart';
import 'package:cerebro/providers/medication_provider.dart';
import 'package:cerebro/providers/notification_provider.dart';
import 'package:cerebro/screens/medication_form_screen.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/services/notification_service.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:cerebro/utils/medication_reminder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class _DailyAlarm {
  const _DailyAlarm({
    required this.id,
    required this.title,
    required this.body,
    required this.minutesFromMidnight,
  });

  final String id;
  final String title;
  final String body;
  final int minutesFromMidnight;
}

class FakeNotificationService extends NotificationService {
  FakeNotificationService({this.permissionGranted = true});

  bool permissionGranted;
  final alarms = <String, _DailyAlarm>{};
  final canceledIds = <int>[];

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleDailyMedication({
    required String id,
    required String title,
    required String body,
    required int minutesFromMidnight,
  }) async {
    alarms[id] = _DailyAlarm(
      id: id,
      title: title,
      body: body,
      minutesFromMidnight: minutesFromMidnight,
    );
  }

  @override
  Future<void> cancelDailyMedication(String id) async {
    canceledIds.add(NotificationService.idForDailyMedication(id));
    alarms.remove(id);
  }

  @override
  Future<void> cancel(int id) async {
    canceledIds.add(id);
  }
}

void main() {
  late Directory tempDir;
  late FakeNotificationService notifications;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_med_');
    await HiveService.initForTest(tempDir.path);
    notifications = FakeNotificationService();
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

  ProviderContainer container() {
    return ProviderContainer(
      overrides: [notificationServiceProvider.overrideWithValue(notifications)],
    );
  }

  Medication med({
    required String id,
    bool reminder = false,
    int? minutes,
    String name = 'Paracetamol',
    double dose = 2.5,
  }) {
    return Medication(
      id: id,
      name: name,
      dose: dose,
      unit: DoseUnit.ml,
      reason: 'febre',
      at: DateTime(2026, 9, 1, 14),
      reminderEnabled: reminder,
      reminderMinutes: minutes,
      repeatDaily: reminder,
    );
  }

  test('daily ids do not collide with next-dose or feeding ids', () {
    expect(
      NotificationService.idForDailyMedication('med-1'),
      isNot(NotificationService.idForMedication('med-1')),
    );
    expect(
      NotificationService.idForDailyMedication('med-1'),
      isNot(NotificationService.feedingNotificationId),
    );
    expect(
      NotificationService.idForDailyMedication('a'),
      isNot(NotificationService.idForDailyMedication('b')),
    );
    expect(NotificationService.dailyMatchComponents, DateTimeComponents.time);
  });

  test('body uses Portuguese decimal comma', () {
    expect(
      medicationReminderBody(med(id: 'm1', dose: 2.5), portuguese: true),
      'Paracetamol 2,5 ml',
    );
    expect(
      medicationReminderBody(med(id: 'm1', dose: 2), portuguese: true),
      'Paracetamol 2 ml',
    );
  });

  test('nextDailyOccurrence rolls to tomorrow when the time has passed', () {
    final now = DateTime(2026, 9, 1, 21, 0);
    expect(nextDailyOccurrence(20 * 60, now: now), DateTime(2026, 9, 2, 20));
    expect(
      nextDailyOccurrence(21 * 60 + 30, now: now),
      DateTime(2026, 9, 1, 21, 30),
    );
  });

  test(
    'add medicine with 20:00 reminder schedules a daily notification',
    () async {
      final c = container();
      addTearDown(c.dispose);
      c
          .read(medicationListProvider.notifier)
          .add(med(id: 'med-a', reminder: true, minutes: 20 * 60));
      await Future<void>.delayed(Duration.zero);

      expect(notifications.alarms, hasLength(1));
      final alarm = notifications.alarms['med-a']!;
      expect(alarm.minutesFromMidnight, 20 * 60);
      expect(alarm.title, anyOf('Medication', 'Medicamento'));
      expect(alarm.body, anyOf('Paracetamol 2.5 ml', 'Paracetamol 2,5 ml'));
      final stored = c.read(medicationListProvider).single;
      expect(stored.reminderEnabled, isTrue);
      expect(stored.reminderMinutes, 20 * 60);
      expect(
        stored.reminderId,
        NotificationService.idForDailyMedication('med-a'),
      );
      expect(stored.at, DateTime(2026, 9, 1, 14));
    },
  );

  test('edit time to 21:00 cancels old alarm and sets the new time', () async {
    final c = container();
    addTearDown(c.dispose);
    final notifier = c.read(medicationListProvider.notifier);
    notifier.add(med(id: 'med-a', reminder: true, minutes: 20 * 60));
    await Future<void>.delayed(Duration.zero);
    final firstId = NotificationService.idForDailyMedication('med-a');

    notifier.update(med(id: 'med-a', reminder: true, minutes: 21 * 60));
    await Future<void>.delayed(Duration.zero);

    expect(notifications.canceledIds, contains(firstId));
    expect(notifications.alarms, hasLength(1));
    expect(notifications.alarms['med-a']!.minutesFromMidnight, 21 * 60);
    expect(c.read(medicationListProvider).single.reminderMinutes, 21 * 60);
  });

  test(
    'disable reminder or delete medicine cancels the notification',
    () async {
      final c = container();
      addTearDown(c.dispose);
      final notifier = c.read(medicationListProvider.notifier);
      notifier.add(med(id: 'med-a', reminder: true, minutes: 20 * 60));
      await Future<void>.delayed(Duration.zero);

      notifier.update(med(id: 'med-a', reminder: false));
      await Future<void>.delayed(Duration.zero);
      expect(notifications.alarms, isEmpty);
      expect(c.read(medicationListProvider).single.reminderEnabled, isFalse);

      notifier.update(med(id: 'med-a', reminder: true, minutes: 20 * 60));
      await Future<void>.delayed(Duration.zero);
      expect(notifications.alarms, hasLength(1));

      notifier.remove('med-a');
      await Future<void>.delayed(Duration.zero);
      expect(notifications.alarms, isEmpty);
      expect(c.read(medicationListProvider), isEmpty);
    },
  );

  test('two medicines keep two independent daily times', () async {
    final c = container();
    addTearDown(c.dispose);
    final notifier = c.read(medicationListProvider.notifier);
    notifier.add(
      med(id: 'med-a', reminder: true, minutes: 8 * 60, name: 'Vitamina D'),
    );
    notifier.add(
      med(id: 'med-b', reminder: true, minutes: 20 * 60, name: 'Ferro'),
    );
    await Future<void>.delayed(Duration.zero);

    expect(notifications.alarms, hasLength(2));
    expect(notifications.alarms['med-a']!.minutesFromMidnight, 8 * 60);
    expect(notifications.alarms['med-b']!.minutesFromMidnight, 20 * 60);
    expect(
      NotificationService.idForDailyMedication('med-a'),
      isNot(NotificationService.idForDailyMedication('med-b')),
    );
  });

  testWidgets('medication form shows Lembrete and daily hint in Portuguese', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationServiceProvider.overrideWithValue(notifications),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MedicationFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Lembrete'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Lembrete'), findsOneWidget);
    expect(find.text('Hora do lembrete'), findsNothing);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Hora do lembrete'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Hora do lembrete'), findsOneWidget);
    expect(find.text('Notificação todos os dias a esta hora'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('denied permission leaves the reminder switch off', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    notifications.permissionGranted = false;
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationServiceProvider.overrideWithValue(notifications),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MedicationFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Lembrete'),
      80,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final switchTile = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switchTile.value, isFalse);
    expect(find.text('Hora do lembrete'), findsNothing);
    expect(
      find.textContaining('notificações estão desativadas'),
      findsOneWidget,
    );
  });
}
