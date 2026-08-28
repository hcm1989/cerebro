import 'dart:io';

import 'package:cerebro/models/medication.dart';
import 'package:cerebro/models/symptom.dart';
import 'package:cerebro/providers/medication_provider.dart';
import 'package:cerebro/providers/reminder_settings_provider.dart';
import 'package:cerebro/providers/symptom_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_');
    await HiveService.initForTest(tempDir.path);
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('Symptom add+update same id', () {
    const id = 'symptom-1';
    final originalAt = DateTime(2026, 4, 1, 8, 15);
    final updatedAt = DateTime(2026, 4, 1, 10, 45);
    final symptom = Symptom(
      id: id,
      kind: SymptomKind.fever,
      temperatureC: 38.2,
      at: originalAt,
      notes: 'warm',
    );

    final notifier = container.read(symptomListProvider.notifier);
    notifier.add(symptom);
    notifier.update(
      symptom.copyWith(
        at: updatedAt,
        temperatureC: 37.4,
        kind: SymptomKind.colic,
        notes: 'settled',
      ),
    );

    final box = HiveBoxes.symptoms;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.temperatureC, 37.4);
    expect(stored.kind, SymptomKind.colic);
    expect(stored.notes, 'settled');
  });

  test('Medication add+update same id', () {
    const id = 'med-1';
    final originalAt = DateTime(2026, 4, 2, 9);
    final updatedAt = DateTime(2026, 4, 2, 11, 30);
    final nextDose = DateTime(2026, 4, 2, 17);
    final medication = Medication(
      id: id,
      name: 'Paracetamol',
      dose: 2.5,
      unit: DoseUnit.ml,
      reason: 'fever',
      at: originalAt,
    );

    final notifier = container.read(medicationListProvider.notifier);
    notifier.add(medication);
    notifier.update(
      medication.copyWith(
        at: updatedAt,
        dose: 5,
        unit: DoseUnit.drops,
        name: 'Ibuprofen',
        reason: 'pain',
        nextDoseAt: nextDose,
        notes: 'after milk',
      ),
    );

    final box = HiveBoxes.medications;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.dose, 5);
    expect(stored.unit, DoseUnit.drops);
    expect(stored.name, 'Ibuprofen');
    expect(stored.reason, 'pain');
    expect(stored.nextDoseAt, nextDose);
    expect(stored.notes, 'after milk');
  });

  test('update with unknown id does not create a row', () {
    final at = DateTime(2026, 4, 5, 12);

    container.read(symptomListProvider.notifier).update(
      Symptom(
        id: 'missing-symptom',
        kind: SymptomKind.other,
        at: at,
      ),
    );
    container.read(medicationListProvider.notifier).update(
      Medication(
        id: 'missing-med',
        name: 'Vitamin D',
        dose: 400,
        unit: DoseUnit.mg,
        reason: 'supplement',
        at: at,
      ),
    );

    expect(HiveBoxes.symptoms.length, 0);
    expect(HiveBoxes.medications.length, 0);
  });

  test('update with empty id does not create a row', () {
    final at = DateTime(2026, 4, 5, 12);

    container.read(symptomListProvider.notifier).update(
      Symptom(id: '', kind: SymptomKind.fever, at: at),
    );
    container.read(medicationListProvider.notifier).update(
      Medication(
        id: '',
        name: 'Drops',
        dose: 1,
        unit: DoseUnit.drops,
        reason: 'colic',
        at: at,
      ),
    );

    expect(HiveBoxes.symptoms.length, 0);
    expect(HiveBoxes.medications.length, 0);
  });

  test('temperatureC is optional', () {
    const id = 'symptom-optional';
    final at = DateTime(2026, 4, 6, 14);

    container.read(symptomListProvider.notifier).add(
      Symptom(id: id, kind: SymptomKind.colic, at: at, notes: 'crying'),
    );

    final stored = HiveBoxes.symptoms.get(id)!;
    expect(stored.temperatureC, isNull);
    expect(stored.kind, SymptomKind.colic);
    expect(stored.notes, 'crying');
  });

  test('nextDoseAt is optional', () {
    const id = 'med-optional';
    final at = DateTime(2026, 4, 6, 15);

    container.read(medicationListProvider.notifier).add(
      Medication(
        id: id,
        name: 'Simethicone',
        dose: 0.3,
        unit: DoseUnit.ml,
        reason: 'gas',
        at: at,
      ),
    );

    final stored = HiveBoxes.medications.get(id)!;
    expect(stored.nextDoseAt, isNull);
    expect(stored.notes, '');
    expect(stored.dose, 0.3);
  });

  test('initForTest opens health boxes', () {
    expect(Hive.isBoxOpen(HiveService.symptomsBox), isTrue);
    expect(Hive.isBoxOpen(HiveService.medicationsBox), isTrue);
  });

  test('remove deletes the hive row', () {
    const symptomId = 'symptom-del';
    const medId = 'med-del';
    final at = DateTime(2026, 4, 7, 9);
    container.read(symptomListProvider.notifier).add(
      Symptom(id: symptomId, kind: SymptomKind.fever, at: at),
    );
    container.read(medicationListProvider.notifier).add(
      Medication(
        id: medId,
        name: 'Drops',
        dose: 1,
        unit: DoseUnit.drops,
        reason: 'colic',
        at: at,
      ),
    );

    container.read(symptomListProvider.notifier).remove(symptomId);
    container.read(medicationListProvider.notifier).remove(medId);

    expect(HiveBoxes.symptoms.length, 0);
    expect(HiveBoxes.medications.length, 0);
  });

  test('copyWith can clear nextDoseAt and temperatureC', () {
    final at = DateTime(2026, 4, 8, 10);
    final next = DateTime(2026, 4, 8, 16);
    final symptom = Symptom(
      id: 's-clear',
      kind: SymptomKind.fever,
      temperatureC: 38.1,
      at: at,
    );
    final medication = Medication(
      id: 'm-clear',
      name: 'Paracetamol',
      dose: 2.5,
      unit: DoseUnit.ml,
      reason: 'fever',
      at: at,
      nextDoseAt: next,
    );

    expect(symptom.copyWith(temperatureC: null).temperatureC, isNull);
    expect(medication.copyWith(nextDoseAt: null).nextDoseAt, isNull);
  });

  test('reminder settings persist in the settings box', () {
    final notifier = container.read(reminderSettingsProvider.notifier);
    notifier.setFeedingReminderEnabled(false);
    notifier.setFeedingReminderHours(4);
    notifier.setWeighReminderDays(5);
    notifier.setNotificationsEnabled(true);
    notifier.snoozeThirtyMinutes();

    expect(HiveBoxes.settings.get(HiveService.feedingReminderEnabledKey), false);
    expect(HiveBoxes.settings.get(HiveService.feedingReminderHoursKey), 4.0);
    expect(HiveBoxes.settings.get(HiveService.weighReminderDaysKey), 5);
    expect(HiveBoxes.settings.get(HiveService.notificationsEnabledKey), true);
    expect(
      HiveBoxes.settings.get(HiveService.reminderSnoozeUntilKey),
      isA<String>(),
    );

    container.dispose();
    container = ProviderContainer();
    final restored = container.read(reminderSettingsProvider);
    expect(restored.feedingReminderEnabled, false);
    expect(restored.feedingReminderHours, 4.0);
    expect(restored.weighReminderDays, 5);
    expect(restored.notificationsEnabled, true);
    expect(restored.snoozeUntil, isNotNull);
  });
}
