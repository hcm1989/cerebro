import 'package:cerebro/models/appointment.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/medication.dart';
import 'package:cerebro/models/reminder.dart';
import 'package:cerebro/models/reminder_settings.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/vaccine.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/utils/date_utils.dart';
import 'package:cerebro/utils/reminder_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReminderEngine.evaluate', () {
    test('3h feeding gap fires', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.feedingDue);
      expect(reminders.single.hoursLabel, '3h 00m');
      expect(reminders.single.relatedId, 'f1');
    });

    test('2h feeding gap does not fire', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 2)))],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
      );

      expect(reminders, isEmpty);
    });

    test('snooze suppresses feeding', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: const [],
        settings: ReminderSettings(
          weighReminderEnabled: false,
          snoozeUntil: now.add(const Duration(minutes: 30)),
        ),
        now: now,
      );

      expect(reminders, isEmpty);
    });

    test('weigh after 7 days', () {
      final last = DateTime(2026, 1, 1);
      final now = DateTime(2026, 1, 8, 12);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: [_babyWeight('w1', last)],
        medications: const [],
        settings: const ReminderSettings(feedingReminderEnabled: false),
        now: now,
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.weighBaby);
      expect(reminders.single.relatedId, 'w1');
    });

    test('medication due', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: [
          _medication('m1', nextDoseAt: now.subtract(const Duration(minutes: 1))),
          _medication(
            'm2',
            nextDoseAt: now.add(const Duration(hours: 2)),
          ),
        ],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.medicationDue);
      expect(reminders.single.relatedId, 'm1');
    });

    test('quiet window suppresses feeding but not medication', () {
      final now = DateTime(2026, 1, 1, 2);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: now)],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.medicationDue);
    });

    test('switch off keeps feeding during quiet hours and in-progress sleep', () {
      final now = DateTime(2026, 1, 1, 2);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: now)],
        settings: const ReminderSettings(
          weighReminderEnabled: false,
          suppressNightFeedingReminders: false,
        ),
        now: now,
        sleeps: [
          SleepSession(id: 's1', start: now.subtract(const Duration(hours: 1))),
        ],
      );

      expect(
        reminders.map((r) => r.kind),
        containsAll([ReminderKind.feedingDue, ReminderKind.medicationDue]),
      );
    });

    test('feeding still fires outside the quiet window', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
      );

      expect(reminders.single.kind, ReminderKind.feedingDue);
    });

    test('daytime in-progress nap does not hide feeding', () {
      final now = DateTime(2026, 1, 1, 17, 1);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3, minutes: 3)))],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: now)],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
        sleeps: [
          SleepSession(id: 'nap', start: DateTime(2026, 1, 1, 16)),
        ],
      );

      expect(
        reminders.map((r) => r.kind),
        containsAll([ReminderKind.feedingDue, ReminderKind.medicationDue]),
      );
      expect(
        reminders.firstWhere((r) => r.kind == ReminderKind.feedingDue).hoursLabel,
        '3h 03m',
      );
    });

    test('night sleep in progress suppresses feeding only', () {
      final now = DateTime(2026, 1, 1, 22);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: now)],
        settings: const ReminderSettings(weighReminderEnabled: false),
        now: now,
        sleeps: [
          SleepSession(id: 's1', start: DateTime(2026, 1, 1, 20, 15)),
        ],
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.medicationDue);
    });

    test('snooze does not suppress medication due', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: now)],
        settings: ReminderSettings(
          weighReminderEnabled: false,
          snoozeUntil: now.add(const Duration(minutes: 30)),
        ),
        now: now,
      );

      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.medicationDue);
    });

    test('dismissed feeding id hides until last feeding changes', () {
      final now = DateTime(2026, 1, 1, 15);
      final hidden = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          weighReminderEnabled: false,
          dismissedFeedingId: 'f1',
        ),
        now: now,
      );
      expect(hidden, isEmpty);

      final shown = ReminderEngine.evaluate(
        feedings: [
          _feeding('f1', now.subtract(const Duration(hours: 4))),
          _feeding('f2', now.subtract(const Duration(hours: 3))),
        ],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          weighReminderEnabled: false,
          dismissedFeedingId: 'f1',
        ),
        now: now,
      );
      expect(shown, hasLength(1));
      expect(shown.single.relatedId, 'f2');
    });

    test('weigh after 6 days does not fire', () {
      final last = DateTime(2026, 1, 1);
      final now = DateTime(2026, 1, 7, 12);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: [_babyWeight('w1', last)],
        medications: const [],
        settings: const ReminderSettings(feedingReminderEnabled: false),
        now: now,
      );
      expect(reminders, isEmpty);
    });

    test('dismissed medication hides until nextDoseAt changes', () {
      final now = DateTime(2026, 1, 1, 15);
      final dueAt = now.subtract(const Duration(minutes: 1));
      final hidden = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: dueAt)],
        settings: ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
          dismissedMedicationId: 'm1',
          dismissedMedicationAtMillis: dueAt.millisecondsSinceEpoch,
        ),
        now: now,
      );
      expect(hidden, isEmpty);

      final later = dueAt.add(const Duration(hours: 4));
      final shown = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: [_medication('m1', nextDoseAt: later)],
        settings: ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
          dismissedMedicationId: 'm1',
          dismissedMedicationAtMillis: dueAt.millisecondsSinceEpoch,
        ),
        now: later.add(const Duration(minutes: 1)),
      );
      expect(shown, hasLength(1));
      expect(shown.single.relatedId, 'm1');
    });

    test('vaccine due within one day fires', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
        vaccines: [
          _vaccine(
            'v1',
            startOfLocalDay(now.add(const Duration(days: 1))),
          ),
        ],
      );
      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.vaccineDue);
      expect(reminders.single.relatedId, 'v1');
      expect(reminders.single.message, 'hexavalente');
    });

    test('given vaccine does not fire', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
        vaccines: [
          _vaccine(
            'v1',
            startOfLocalDay(now),
            givenDate: now,
          ),
        ],
      );
      expect(reminders, isEmpty);
    });

    test('vaccine more than one day away does not fire', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
        vaccines: [
          _vaccine(
            'v1',
            startOfLocalDay(now.add(const Duration(days: 2))),
          ),
        ],
      );
      expect(reminders, isEmpty);
    });

    test('appointment due within one day fires', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
        appointments: [
          _appointment('a1', now.add(const Duration(hours: 20))),
        ],
      );
      expect(reminders, hasLength(1));
      expect(reminders.single.kind, ReminderKind.appointmentDue);
      expect(reminders.single.relatedId, 'a1');
      expect(reminders.single.message, 'Pediatrician');
    });

    test('appointment reminderOff does not fire', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: const [],
        babyWeights: const [],
        medications: const [],
        settings: const ReminderSettings(
          feedingReminderEnabled: false,
          weighReminderEnabled: false,
        ),
        now: now,
        appointments: [
          _appointment('a1', now, reminderOn: false),
        ],
      );
      expect(reminders, isEmpty);
    });

    test('snooze does not suppress vaccine or appointment', () {
      final now = DateTime(2026, 1, 1, 15);
      final reminders = ReminderEngine.evaluate(
        feedings: [_feeding('f1', now.subtract(const Duration(hours: 3)))],
        babyWeights: const [],
        medications: const [],
        settings: ReminderSettings(
          weighReminderEnabled: false,
          snoozeUntil: now.add(const Duration(minutes: 30)),
        ),
        now: now,
        vaccines: [_vaccine('v1', startOfLocalDay(now))],
        appointments: [_appointment('a1', now)],
      );
      expect(reminders, hasLength(2));
      expect(
        reminders.map((r) => r.kind),
        containsAll([ReminderKind.vaccineDue, ReminderKind.appointmentDue]),
      );
    });
  });
}

Feeding _feeding(String id, DateTime at) {
  return Feeding(
    id: id,
    kind: FeedingKind.breast,
    side: BreastSide.left,
    durationSeconds: 600,
    at: at,
  );
}

WeightEntry _babyWeight(String id, DateTime date) {
  return WeightEntry(
    id: id,
    kg: 4.2,
    subject: WeightSubject.baby,
    date: date,
  );
}

Medication _medication(String id, {DateTime? nextDoseAt}) {
  return Medication(
    id: id,
    name: 'Paracetamol',
    dose: 2.5,
    unit: DoseUnit.ml,
    reason: 'fever',
    at: DateTime(2026, 1, 1, 10),
    nextDoseAt: nextDoseAt,
  );
}

Vaccine _vaccine(String id, DateTime scheduledDate, {DateTime? givenDate}) {
  return Vaccine(
    id: id,
    name: 'hexavalente',
    scheduledDate: scheduledDate,
    givenDate: givenDate,
  );
}

Appointment _appointment(
  String id,
  DateTime at, {
  bool reminderOn = true,
}) {
  return Appointment(
    id: id,
    title: 'Pediatrician',
    at: at,
    reminderOn: reminderOn,
  );
}
