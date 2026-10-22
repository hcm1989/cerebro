import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/models/reminder_settings.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/services/notification_service.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:cerebro/utils/anniversary.dart';
import 'package:cerebro/widgets/anniversary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  final birth = DateTime(2026, 4, 30);

  test('31 Jan clamps to last day of February', () {
    final jan31 = DateTime(2026, 1, 31);
    expect(occurrenceInMonth(jan31, 2026, 2), DateTime(2026, 2, 28));
    expect(occurrenceInMonth(jan31, 2028, 2), DateTime(2028, 2, 29));
    expect(isMonthiversaryOn(jan31, DateTime(2026, 2, 28)), isTrue);
    expect(monthiversaryMonths(jan31, DateTime(2026, 2, 28)), 1);
  });

  test('mêsversário skips the birthday; birthday wins', () {
    expect(isBirthdayOn(birth, DateTime(2027, 4, 30)), isTrue);
    expect(isMonthiversaryOn(birth, DateTime(2027, 4, 30)), isFalse);
    expect(isMonthiversaryOn(birth, DateTime(2026, 9, 30)), isTrue);
    expect(monthiversaryMonths(birth, DateTime(2026, 9, 30)), 5);
    expect(nextMonthiversaryDate(birth, DateTime(2026, 9, 1)), DateTime(2026, 9, 30));
    expect(nextMonthiversaryDate(birth, DateTime(2027, 4, 1)), DateTime(2027, 5, 30));
  });

  test('next birthday is the first year with age >= 1', () {
    expect(nextBirthdayDate(birth, DateTime(2026, 4, 30)), DateTime(2027, 4, 30));
    expect(nextBirthdayDate(birth, DateTime(2027, 4, 30)), DateTime(2027, 4, 30));
    expect(birthdayYears(birth, DateTime(2027, 4, 30)), 1);
  });

  test('today event is per baby; twins each get one', () {
    final benjamin = BabyProfile(
      id: 'b1',
      name: 'Benjamin',
      birthDate: birth,
    );
    final clara = BabyProfile(
      id: 'b2',
      name: 'Clara',
      birthDate: DateTime(2026, 3, 10),
    );
    final now = DateTime(2026, 9, 30, 12);
    final bEvent = todayAnniversary(
      baby: benjamin,
      now: now,
      birthdayEnabled: true,
      monthiversaryEnabled: true,
    );
    final cEvent = todayAnniversary(
      baby: clara,
      now: now,
      birthdayEnabled: true,
      monthiversaryEnabled: true,
    );
    expect(bEvent?.kind, AnniversaryKind.monthiversary);
    expect(bEvent?.ageCount, 5);
    expect(cEvent, isNull);

    final birthday = todayAnniversary(
      baby: benjamin,
      now: DateTime(2027, 4, 30),
      birthdayEnabled: true,
      monthiversaryEnabled: true,
    );
    expect(birthday?.kind, AnniversaryKind.birthday);
    expect(birthday?.ageCount, 1);
  });

  test('09:00 notification is today before 9, else next occurrence', () {
    final morning = DateTime(2026, 9, 30, 8);
    expect(
      upcomingMonthiversaryNotificationAts(birth, morning).first,
      DateTime(2026, 9, 30, 9),
    );
    final afternoon = DateTime(2026, 9, 30, 10);
    expect(
      upcomingMonthiversaryNotificationAts(birth, afternoon).first,
      DateTime(2026, 10, 30, 9),
    );
    expect(
      nextBirthdayNotificationAt(birth, DateTime(2027, 4, 30, 8)),
      DateTime(2027, 4, 30, 9),
    );
  });

  test('Portuguese copy matches the spec', () {
    final l10n = lookupAppLocalizations(const Locale('pt', 'PT'));
    expect(l10n.birthdayTitle('Benjamin'), 'Aniversário do Benjamin');
    expect(l10n.birthdayBody(1), 'Faz 1 ano hoje');
    expect(l10n.monthiversary, 'Mêsversário');
    expect(l10n.monthiversaryBody('Benjamin', 5), 'Benjamin faz 5 meses hoje');
    expect(l10n.homeBirthday(1), 'Aniversário — 1 ano');
    expect(l10n.homeMonthiversary('Benjamin', 5), 'Benjamin faz 5 meses hoje');
    expect(l10n.nextMonthiversary('30/09'), 'Próximo mêsversário 30/09');
  });

  test('dismissed anniversary hides for that baby and day only', () {
    final settings = ReminderSettings(
      dismissedAnniversaryBabyId: 'b1',
      dismissedAnniversaryDateMillis:
          DateTime(2026, 9, 30).millisecondsSinceEpoch,
    );
    expect(
      settings.isAnniversaryDismissed('b1', DateTime(2026, 9, 30, 12)),
      isTrue,
    );
    expect(
      settings.isAnniversaryDismissed('b2', DateTime(2026, 9, 30, 12)),
      isFalse,
    );
    expect(
      settings.isAnniversaryDismissed('b1', DateTime(2026, 10, 1)),
      isFalse,
    );
  });

  test('birthday and monthiversary ids do not collide with feeding', () {
    expect(
      NotificationService.idForBirthday('b1'),
      isNot(NotificationService.feedingNotificationId),
    );
    expect(
      NotificationService.idForMonthiversary('b1', 0),
      isNot(NotificationService.idForBirthday('b1')),
    );
    expect(
      NotificationService.idForMonthiversary('b1', 0),
      isNot(NotificationService.idForMonthiversary('b2', 0)),
    );
  });

  group('widgets', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('cerebro_anniv_');
      await HiveService.initForTest(tempDir.path);
    });

    setUp(() async {
      await HiveBoxes.babyProfiles.clear();
      await HiveBoxes.settings.clear();
      await HiveBoxes.recordSync.clear();
    });

    tearDownAll(() async {
      try {
        await Hive.close().timeout(const Duration(seconds: 2));
      } catch (_) {}
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } on FileSystemException {
        // Windows can keep a handle open briefly after Hive.close.
      }
    });

    Widget wrap(Widget child) {
      return ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );
    }

    BabyProfile benjaminOnMonthiversary(DateTime now) {
      final month = DateTime(now.year, now.month - 5);
      return BabyProfile(
        id: 'b1',
        name: 'Benjamin',
        birthDate: occurrenceInMonth(
          DateTime(month.year, month.month, now.day),
          month.year,
          month.month,
        ),
      );
    }

    testWidgets(
      'Home card shows mêsversário and dismisses for the day',
      timeout: const Timeout(Duration(seconds: 20)),
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);

        final now = DateTime.now();
        final baby = benjaminOnMonthiversary(now);
        HiveBoxes.babyProfiles.put(baby.id, baby);
        HiveBoxes.settings.put(HiveService.activeBabyIdKey, baby.id);

        await tester.pumpWidget(wrap(const Scaffold(body: AnniversaryCard())));
        await tester.pump();
        expect(find.text('Benjamin faz 5 meses hoje'), findsOneWidget);

        await tester.tap(find.text('Dispensar'));
        await tester.pump();
        expect(find.text('Benjamin faz 5 meses hoje'), findsNothing);
      },
    );
  });
}
