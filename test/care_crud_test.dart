import 'dart:io';

import 'package:cerebro/models/appointment.dart';
import 'package:cerebro/models/vaccine.dart';
import 'package:cerebro/providers/appointment_provider.dart';
import 'package:cerebro/providers/vaccine_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/next_care.dart';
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

  test('Vaccine and Appointment adapter typeIds are 10 and 11', () {
    expect(VaccineAdapter().typeId, 10);
    expect(AppointmentAdapter().typeId, 11);
  });

  test('next care is soonest ungiven vaccine or future appointment', () {
    final now = DateTime(2026, 6, 1, 12);
    final next = pickNextCare(
      vaccines: [
        Vaccine(
          id: 'v-late',
          name: 'later',
          scheduledDate: DateTime(2026, 8, 1),
        ),
        Vaccine(
          id: 'v-soon',
          name: 'soon',
          scheduledDate: DateTime(2026, 7, 1),
        ),
        Vaccine(
          id: 'v-given',
          name: 'given',
          scheduledDate: DateTime(2026, 6, 2),
          givenDate: now,
        ),
      ],
      appointments: [
        Appointment(
          id: 'a1',
          title: 'Check-up',
          at: DateTime(2026, 6, 15, 9),
        ),
        Appointment(
          id: 'a-past',
          title: 'Yesterday',
          at: DateTime(2026, 5, 31, 9),
        ),
      ],
      now: now,
    );
    expect(next, isNotNull);
    expect(next!.title, 'Check-up');
    expect(next.isDateOnly, isFalse);
  });

  test('overdue ungiven vaccine beats later appointment as next care', () {
    final now = DateTime(2026, 6, 1, 12);
    final next = pickNextCare(
      vaccines: [
        Vaccine(
          id: 'v-overdue',
          name: 'hexavalente',
          scheduledDate: DateTime(2026, 5, 1),
        ),
      ],
      appointments: [
        Appointment(
          id: 'a1',
          title: 'Check-up',
          at: DateTime(2026, 6, 15, 9),
        ),
      ],
      now: now,
    );
    expect(next?.title, 'hexavalente');
    expect(next?.isDateOnly, isTrue);
  });

  test('Vaccine add+update same id', () {
    const id = 'vac-1';
    final original = DateTime(2026, 5, 1);
    final updated = DateTime(2026, 5, 15);
    final vaccine = Vaccine(
      id: id,
      name: 'hexavalente',
      scheduledDate: original,
      notes: 'first',
      reminderOn: true,
    );

    final notifier = container.read(vaccineListProvider.notifier);
    notifier.add(vaccine);
    notifier.update(
      vaccine.copyWith(
        name: 'pneumococo',
        scheduledDate: updated,
        notes: 'clinic',
        reminderOn: false,
      ),
    );

    final box = HiveBoxes.vaccines;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.name, 'pneumococo');
    expect(stored.scheduledDate, startOfLocalDay(updated));
    expect(stored.notes, 'clinic');
    expect(stored.reminderOn, false);
    expect(stored.givenDate, isNull);
  });

  test('Vaccine mark given sets givenDate', () {
    const id = 'vac-given';
    final scheduled = DateTime(2026, 6, 1);
    final givenAt = DateTime(2026, 6, 2, 11, 30);
    final vaccine = Vaccine(
      id: id,
      name: 'sarampo',
      scheduledDate: scheduled,
    );

    final notifier = container.read(vaccineListProvider.notifier);
    notifier.add(vaccine);
    notifier.update(vaccine.copyWith(givenDate: givenAt));

    final stored = HiveBoxes.vaccines.get(id)!;
    expect(stored.id, id);
    expect(stored.givenDate, givenAt);
    expect(stored.isGiven, isTrue);
    expect(stored.scheduledDate, startOfLocalDay(scheduled));
  });

  test('Appointment add+update same id', () {
    const id = 'apt-1';
    final originalAt = DateTime(2026, 5, 10, 9);
    final updatedAt = DateTime(2026, 5, 12, 14, 15);
    final appointment = Appointment(
      id: id,
      title: 'Pediatrician',
      at: originalAt,
      place: 'Hospital',
    );

    final notifier = container.read(appointmentListProvider.notifier);
    notifier.add(appointment);
    notifier.update(
      appointment.copyWith(
        title: 'Check-up',
        at: updatedAt,
        place: 'Clinic',
        notes: 'bring book',
        reminderOn: false,
      ),
    );

    final box = HiveBoxes.appointments;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.title, 'Check-up');
    expect(stored.at, updatedAt);
    expect(stored.place, 'Clinic');
    expect(stored.notes, 'bring book');
    expect(stored.reminderOn, false);
  });

  test('update with unknown id does not create a row', () {
    final at = DateTime(2026, 5, 20, 10);
    container.read(vaccineListProvider.notifier).update(
      Vaccine(
        id: 'missing-vac',
        name: 'extra',
        scheduledDate: at,
      ),
    );
    container.read(appointmentListProvider.notifier).update(
      Appointment(
        id: 'missing-apt',
        title: 'Dentist',
        at: at,
      ),
    );

    expect(HiveBoxes.vaccines.length, 0);
    expect(HiveBoxes.appointments.length, 0);
  });

  test('update with empty id does not create a row', () {
    final at = DateTime(2026, 5, 21, 10);
    container.read(vaccineListProvider.notifier).update(
      Vaccine(id: '', name: 'extra', scheduledDate: at),
    );
    container.read(appointmentListProvider.notifier).update(
      Appointment(id: '', title: 'Consult', at: at),
    );

    expect(HiveBoxes.vaccines.length, 0);
    expect(HiveBoxes.appointments.length, 0);
  });

  test('remove deletes the hive row', () {
    const vacId = 'vac-del';
    const aptId = 'apt-del';
    final at = DateTime(2026, 5, 22, 9);
    container.read(vaccineListProvider.notifier).add(
      Vaccine(id: vacId, name: 'meningococo', scheduledDate: at),
    );
    container.read(appointmentListProvider.notifier).add(
      Appointment(id: aptId, title: 'Nurse', at: at),
    );

    container.read(vaccineListProvider.notifier).remove(vacId);
    container.read(appointmentListProvider.notifier).remove(aptId);

    expect(HiveBoxes.vaccines.length, 0);
    expect(HiveBoxes.appointments.length, 0);
  });

  test('initForTest opens care boxes', () {
    expect(Hive.isBoxOpen(HiveService.vaccinesBox), isTrue);
    expect(Hive.isBoxOpen(HiveService.appointmentsBox), isTrue);
  });

  test('copyWith can clear givenDate', () {
    final at = DateTime(2026, 5, 23);
    final given = DateTime(2026, 5, 24, 8);
    final vaccine = Vaccine(
      id: 'vac-clear',
      name: 'hexavalente',
      scheduledDate: at,
      givenDate: given,
    );
    expect(vaccine.copyWith(givenDate: null).givenDate, isNull);
  });

  test('upcoming vaccines sort by scheduledDate', () {
    final later = DateTime(2026, 8, 1);
    final sooner = DateTime(2026, 7, 1);
    final notifier = container.read(vaccineListProvider.notifier);
    notifier.add(Vaccine(id: 'v-late', name: 'late', scheduledDate: later));
    notifier.add(Vaccine(id: 'v-soon', name: 'soon', scheduledDate: sooner));

    final list = HiveBoxes.vaccines.values.toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    expect(list.first.id, 'v-soon');
    expect(list.last.id, 'v-late');
  });
}
