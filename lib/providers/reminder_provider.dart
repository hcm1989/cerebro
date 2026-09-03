import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/reminder.dart';
import '../models/weight_entry.dart';
import '../utils/date_utils.dart';
import '../utils/medication_reminder.dart';
import '../utils/reminder_engine.dart';
import '../l10n/app_locale.dart';
import 'appointment_provider.dart';
import 'feeding_provider.dart';
import 'locale_settings_provider.dart';
import 'medication_provider.dart';
import 'notification_provider.dart';
import 'reminder_settings_provider.dart';
import 'vaccine_provider.dart';
import 'weight_provider.dart';

final reminderListProvider = Provider<List<AppReminder>>((ref) {
  final feedings = ref.watch(feedingListProvider);
  final weights = ref.watch(weightListProvider);
  final medications = ref.watch(medicationListProvider);
  final vaccines = ref.watch(vaccineListProvider);
  final appointments = ref.watch(appointmentListProvider);
  final settings = ref.watch(reminderSettingsProvider);
  final reminders = ReminderEngine.evaluate(
    feedings: feedings,
    babyWeights: [
      for (final weight in weights)
        if (weight.subject == WeightSubject.baby) weight,
    ],
    medications: medications,
    settings: settings,
    now: DateTime.now(),
    vaccines: vaccines,
    appointments: appointments,
  );
  return [
    for (final reminder in reminders)
      if (reminder.kind == ReminderKind.feedingDue ||
          reminder.kind == ReminderKind.weighBaby ||
          reminder.kind == ReminderKind.medicationDue)
        reminder,
  ];
});

final reminderSyncProvider = Provider<ReminderSync>((ref) {
  return ReminderSync(ref);
});

class ReminderSync {
  ReminderSync(this._ref);

  final Ref _ref;

  Future<void> scheduleFromState() async {
    final service = _ref.read(notificationServiceProvider);
    final settings = _ref.read(reminderSettingsProvider);
    final feedings = _ref.read(feedingListProvider);
    final weights = _ref.read(weightListProvider);
    final medications = _ref.read(medicationListProvider);
    final vaccines = _ref.read(vaccineListProvider);
    final appointments = _ref.read(appointmentListProvider);

    await service.cancelAll();

    final pt = _ref.read(localeSettingsProvider) == AppLocale.ptPT;
    final medicationTitle = pt ? 'Medicamento' : 'Medication';
    for (final medication in medications) {
      if (!medication.reminderEnabled || medication.reminderMinutes == null) {
        continue;
      }
      await service.scheduleDailyMedication(
        id: medication.id,
        title: medicationTitle,
        body: medicationReminderBody(medication, portuguese: pt),
        minutesFromMidnight: medication.reminderMinutes!,
      );
    }

    if (!settings.notificationsEnabled) return;

    final appTitle = 'Cerebro';
    final feedingBody = pt ? 'Hora de alimentar' : 'Time to feed';
    final weighBody = pt ? 'Hora de pesar o bebé' : 'Time to weigh the baby';
    final medicationBody = pt ? 'Medicamento devido' : 'Medication due';
    final vaccineBody = pt ? 'Vacina agendada' : 'Vaccine due';
    final appointmentBody = pt ? 'Consulta' : 'Appointment';

    if (settings.feedingReminderEnabled && feedings.isNotEmpty) {
      var last = feedings.first;
      for (final feeding in feedings) {
        if (feeding.at.isAfter(last.at)) last = feeding;
      }
      final when = last.at.add(
        Duration(
          milliseconds: (settings.feedingReminderHours * 3600 * 1000).round(),
        ),
      );
      await service.scheduleFeedingReminder(
        when,
        quietHoursStart: settings.quietHoursStart,
        quietHoursEnd: settings.quietHoursEnd,
        title: appTitle,
        body: feedingBody,
      );
    }

    if (settings.weighReminderEnabled) {
      final babies = [
        for (final weight in weights)
          if (weight.subject == WeightSubject.baby) weight,
      ];
      if (babies.isNotEmpty) {
        var last = babies.first;
        for (final entry in babies) {
          if (entry.date.isAfter(last.date)) last = entry;
        }
        final dueDay = startOfLocalDay(last.date)
            .add(Duration(days: settings.weighReminderDays));
        final when = DateTime(dueDay.year, dueDay.month, dueDay.day, 10);
        await service.scheduleWeighReminder(
          when,
          quietHoursStart: settings.quietHoursStart,
          quietHoursEnd: settings.quietHoursEnd,
          title: appTitle,
          body: weighBody,
        );
      }
    }

    for (final medication in medications) {
      final next = medication.nextDoseAt;
      if (next == null) continue;
      await service.scheduleMedication(
        medication.id,
        medication.name,
        next,
        body: medicationBody,
      );
    }

    for (final vaccine in vaccines) {
      if (!vaccine.reminderOn || vaccine.givenDate != null) continue;
      final day = startOfLocalDay(vaccine.scheduledDate);
      final when = DateTime(day.year, day.month, day.day, 10);
      await service.scheduleVaccine(
        vaccine.id,
        vaccine.name,
        when,
        quietHoursStart: settings.quietHoursStart,
        quietHoursEnd: settings.quietHoursEnd,
        body: vaccineBody,
      );
    }

    for (final appointment in appointments) {
      if (!appointment.reminderOn) continue;
      await service.scheduleAppointment(
        appointment.id,
        appointment.title,
        appointment.at,
        quietHoursStart: settings.quietHoursStart,
        quietHoursEnd: settings.quietHoursEnd,
        body: appointmentBody,
      );
    }
  }
}
