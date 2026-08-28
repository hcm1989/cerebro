import '../models/appointment.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/reminder.dart';
import '../models/reminder_settings.dart';
import '../models/vaccine.dart';
import '../models/weight_entry.dart';
import 'date_utils.dart';

class ReminderEngine {
  static List<AppReminder> evaluate({
    required List<Feeding> feedings,
    required List<WeightEntry> babyWeights,
    required List<Medication> medications,
    required ReminderSettings settings,
    required DateTime now,
    List<Vaccine> vaccines = const [],
    List<Appointment> appointments = const [],
  }) {
    final reminders = <AppReminder>[];
    final snoozed = settings.isSnoozedAt(now);

    if (!snoozed) {
      final feeding = _feedingDue(feedings, settings, now);
      if (feeding != null) reminders.add(feeding);
      final weigh = _weighBaby(babyWeights, settings, now);
      if (weigh != null) reminders.add(weigh);
    }

    for (final medication in medications) {
      final reminder = _medicationDue(medication, settings, now);
      if (reminder != null) reminders.add(reminder);
    }
    for (final vaccine in vaccines) {
      final reminder = _vaccineDue(vaccine, now);
      if (reminder != null) reminders.add(reminder);
    }
    for (final appointment in appointments) {
      final reminder = _appointmentDue(appointment, now);
      if (reminder != null) reminders.add(reminder);
    }
    return reminders;
  }

  static AppReminder? _feedingDue(
    List<Feeding> feedings,
    ReminderSettings settings,
    DateTime now,
  ) {
    if (!settings.feedingReminderEnabled || feedings.isEmpty) return null;

    var last = feedings.first;
    for (final feeding in feedings) {
      if (feeding.at.isAfter(last.at)) last = feeding;
    }

    final threshold = Duration(
      milliseconds: (settings.feedingReminderHours * 3600 * 1000).round(),
    );
    final age = now.difference(last.at);
    if (age < threshold) return null;

    if (settings.dismissedFeedingAtMillis == last.at.millisecondsSinceEpoch) {
      return null;
    }
    if (settings.dismissedFeedingId != null &&
        settings.dismissedFeedingId == last.id) {
      return null;
    }

    return AppReminder(
      id: 'feedingDue',
      kind: ReminderKind.feedingDue,
      hoursLabel: _hoursLabel(age),
      relatedId: last.id,
      at: last.at,
      titleKey: 'hoursSinceLastFeeding',
    );
  }

  static AppReminder? _weighBaby(
    List<WeightEntry> babyWeights,
    ReminderSettings settings,
    DateTime now,
  ) {
    if (!settings.weighReminderEnabled || babyWeights.isEmpty) return null;

    var last = babyWeights.first;
    for (final entry in babyWeights) {
      if (entry.date.isAfter(last.date)) last = entry;
    }

    final lastDay = startOfLocalDay(last.date);
    final today = startOfLocalDay(now);
    if (today.difference(lastDay).inDays < settings.weighReminderDays) {
      return null;
    }

    if (settings.dismissedWeightDateMillis == lastDay.millisecondsSinceEpoch) {
      return null;
    }
    if (settings.dismissedWeightId != null &&
        settings.dismissedWeightId == last.id) {
      return null;
    }

    return AppReminder(
      id: 'weighBaby',
      kind: ReminderKind.weighBaby,
      relatedId: last.id,
      at: lastDay,
      titleKey: 'timeToWeighBaby',
    );
  }

  static AppReminder? _medicationDue(
    Medication medication,
    ReminderSettings settings,
    DateTime now,
  ) {
    final nextDoseAt = medication.nextDoseAt;
    if (nextDoseAt == null) return null;
    final window = now.add(const Duration(minutes: 1));
    if (nextDoseAt.isAfter(window)) return null;

    if (settings.dismissedMedicationId == medication.id &&
        settings.dismissedMedicationAtMillis ==
            nextDoseAt.millisecondsSinceEpoch) {
      return null;
    }

    return AppReminder(
      id: 'medicationDue-${medication.id}',
      kind: ReminderKind.medicationDue,
      relatedId: medication.id,
      at: nextDoseAt,
      titleKey: 'medicationDue',
      message: medication.name,
    );
  }

  static AppReminder? _vaccineDue(Vaccine vaccine, DateTime now) {
    if (!vaccine.reminderOn || vaccine.givenDate != null) return null;
    if (!_isDue(vaccine.scheduledDate, now)) return null;
    return AppReminder(
      id: 'vaccineDue-${vaccine.id}',
      kind: ReminderKind.vaccineDue,
      relatedId: vaccine.id,
      at: vaccine.scheduledDate,
      titleKey: 'vaccines',
      message: vaccine.name,
    );
  }

  static AppReminder? _appointmentDue(Appointment appointment, DateTime now) {
    if (!appointment.reminderOn) return null;
    if (!_isDue(appointment.at, now)) return null;
    return AppReminder(
      id: 'appointmentDue-${appointment.id}',
      kind: ReminderKind.appointmentDue,
      relatedId: appointment.id,
      at: appointment.at,
      titleKey: 'appointments',
      message: appointment.title,
    );
  }

  static bool _isDue(DateTime date, DateTime now) {
    return !date.isAfter(now.add(const Duration(days: 1)));
  }

  static String _hoursLabel(Duration age) {
    final hours = age.inMinutes / 60;
    if (hours == hours.roundToDouble()) return '${hours.round()}h';
    return '${hours.toStringAsFixed(1)}h';
  }
}
