import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/utils/age_bands.dart';
import 'package:cerebro/utils/baby_age.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BabyAge.compute', () {
    test('chronological days weeks months', () {
      final profile = BabyProfile(
        id: 'current',
        name: 'Luna',
        birthDate: DateTime(2026, 6, 22),
      );
      final now = DateTime(2026, 8, 26);
      final age = BabyAge.compute(profile, now: now);

      expect(age.calendarDays, 65);
      expect(age.calendarWeeks, 9);
      expect(age.weekRemainderDays, 2);
      expect(age.calendarMonths, 2);
      expect(age.monthRemainderDays, 4);
      expect(age.isPreterm, isFalse);
      expect(age.correctedDays, isNull);
      expect(age.bandDays, 65);
    });

    test('corrected age from gestational weeks', () {
      final profile = BabyProfile(
        id: 'current',
        birthDate: DateTime(2026, 6, 1),
        gestationalWeeks: 34,
      );
      final now = DateTime(2026, 8, 1);
      final age = BabyAge.compute(profile, now: now);

      expect(age.isPreterm, isTrue);
      expect(age.daysBornEarly, 42);
      expect(age.calendarDays, 61);
      expect(age.correctedDays, 61 - 42);
      expect(age.bandDays, 19);
    });

    test('corrected age from due date', () {
      final profile = BabyProfile(
        id: 'current',
        birthDate: DateTime(2026, 2, 1),
        dueDate: DateTime(2026, 3, 15),
      );
      final now = DateTime(2026, 4, 1);
      final age = BabyAge.compute(profile, now: now);

      expect(age.isPreterm, isTrue);
      expect(age.daysBornEarly, 42);
      expect(age.calendarDays, 59);
      expect(age.correctedDays, 17);
      expect(age.bandDays, 17);
    });

    test('term baby with 40 weeks is not preterm', () {
      final profile = BabyProfile(
        id: 'current',
        birthDate: DateTime(2026, 1, 1),
        gestationalWeeks: 40,
      );
      final age = BabyAge.compute(profile, now: DateTime(2026, 2, 1));
      expect(age.isPreterm, isFalse);
      expect(age.daysBornEarly, 0);
      expect(age.bandDays, age.calendarDays);
    });
  });

  group('AgeBands', () {
    test('newborn band is 2h30 feeding', () {
      final band = AgeBands.forDays(10);
      expect(band.id, '0-1m');
      expect(band.feedingInterval, const Duration(hours: 2, minutes: 30));
      expect(band.dailySleep, const Duration(hours: 16));
    });

    test('2-4 month band', () {
      final band = AgeBands.forDays(65);
      expect(band.id, '2-4m');
      expect(band.feedingInterval, const Duration(hours: 3, minutes: 30));
    });

    test('preterm uses corrected days for band', () {
      final profile = BabyProfile(
        id: 'current',
        birthDate: DateTime(2026, 6, 1),
        gestationalWeeks: 34,
      );
      final age = BabyAge.compute(profile, now: DateTime(2026, 8, 1));
      expect(AgeBands.forDays(age.bandDays).id, '0-1m');
      expect(AgeBands.forDays(age.calendarDays).id, '2-4m');
    });
  });
}
