import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder.dart';
import '../models/reminder_settings.dart';
import '../models/weight_entry.dart';
import '../utils/anniversary.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import '../utils/medication_reminder.dart';
import '../utils/night_quiet_window.dart';
import '../utils/reminder_engine.dart';
import '../l10n/app_locale.dart';
import 'appointment_provider.dart';
import 'baby_profile_provider.dart';
import 'clock_provider.dart';
import 'feeding_provider.dart';
import 'locale_settings_provider.dart';
import 'medication_provider.dart';
import 'notification_provider.dart';
import 'reminder_settings_provider.dart';
import 'sleep_provider.dart';
import 'vaccine_provider.dart';
import 'weight_provider.dart';

final nightQuietWindowProvider = Provider<NightQuietWindow>((ref) {
  final sleeps = ref.watch(sleepListProvider);
  final settings = ref.watch(reminderSettingsProvider);
  final learned = NightQuietWindow.fromSleeps(sleeps);
  if (settings.quietHoursMode == QuietHoursMode.manual) {
    return learned.copyWith(
      startMinutes: settings.quietHoursStartMinutes,
      endMinutes: settings.quietHoursEndMinutes,
    );
  }
  return learned;
});

final reminderListProvider = Provider<List<AppReminder>>((ref) {
  final feedings = ref.watch(feedingListProvider);
  final weights = ref.watch(weightListProvider);
  final medications = ref.watch(medicationListProvider);
  final vaccines = ref.watch(vaccineListProvider);
  final appointments = ref.watch(appointmentListProvider);
  final settings = ref.watch(reminderSettingsProvider);
  final sleeps = ref.watch(sleepListProvider);
  final window = ref.watch(nightQuietWindowProvider);
  final reminders = ReminderEngine.evaluate(
    feedings: feedings,
    babyWeights: [
      for (final weight in weights)
        if (weight.subject == WeightSubject.baby) weight,
    ],
    medications: medications,
    settings: settings,
    now: ref.watch(appClockProvider),
    vaccines: vaccines,
    appointments: appointments,
    sleeps: sleeps,
    quietStartMinutes: window.startMinutes,
    quietEndMinutes: window.endMinutes,
  );
  return [
    for (final reminder in reminders)
      if (reminder.kind == ReminderKind.feedingDue ||
          reminder.kind == ReminderKind.weighBaby ||
          reminder.kind == ReminderKind.medicationDue)
        reminder,
  ];
});

final feedingBannerStatusProvider = Provider<FeedingBannerStatus>((ref) {
  final window = ref.watch(nightQuietWindowProvider);
  final status = ReminderEngine.feedingStatus(
    feedings: ref.watch(feedingListProvider),
    settings: ref.watch(reminderSettingsProvider),
    now: ref.watch(appClockProvider),
    sleeps: ref.watch(sleepListProvider),
    quietStartMinutes: window.startMinutes,
    quietEndMinutes: window.endMinutes,
  );
  if (status.reason == FeedingHideReason.lastFeedTooRecent) {
    debugPrint('Oculto: última mama há ${status.hoursLabel ?? ''}');
  }
  return status;
});

final todayAnniversaryProvider = Provider<AnniversaryEvent?>((ref) {
  final baby = ref.watch(babyProfileProvider);
  if (baby == null) return null;
  final settings = ref.watch(reminderSettingsProvider);
  final now = ref.watch(appClockProvider);
  if (settings.isAnniversaryDismissed(baby.id, now)) return null;
  return todayAnniversary(
    baby: baby,
    now: now,
    birthdayEnabled: settings.birthdayReminderEnabled,
    monthiversaryEnabled: settings.monthiversaryEnabled,
  );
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
    final sleeps = _ref.read(sleepListProvider);
    final window = _ref.read(nightQuietWindowProvider);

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
    final weeklyReportBody =
        pt ? 'Relatório da semana' : 'Weekly report';
    await service.scheduleWeeklyReportReminder(
      title: appTitle,
      body: weeklyReportBody,
    );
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
        quietStartMinutes: window.startMinutes,
        quietEndMinutes: window.endMinutes,
        sleepInProgress: NightQuietWindow.hasNightSleepInProgress(sleeps),
        suppressNightFeeding: settings.suppressNightFeedingReminders,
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
        body: vaccineBody,
      );
    }

    for (final appointment in appointments) {
      if (!appointment.reminderOn) continue;
      await service.scheduleAppointment(
        appointment.id,
        appointment.title,
        appointment.at,
        body: appointmentBody,
      );
    }

    final l10n = lookupAppLocalizations(
      pt ? const Locale('pt', 'PT') : const Locale('en'),
    );
    final now = DateTime.now();
    for (final baby in _ref.read(babyListProvider)) {
      final name = babyFirstName(baby.name, l10n.baby);
      if (settings.birthdayReminderEnabled) {
        final at = nextBirthdayNotificationAt(baby.birthDate, now);
        final years = birthdayYears(baby.birthDate, at);
        if (years >= 1) {
          await service.scheduleBirthday(
            babyId: baby.id,
            title: l10n.birthdayTitle(name),
            body: l10n.birthdayBody(years),
            at: at,
          );
        }
      }
      if (settings.monthiversaryEnabled) {
        final ats = upcomingMonthiversaryNotificationAts(baby.birthDate, now);
        for (var i = 0; i < ats.length; i++) {
          final at = ats[i];
          await service.scheduleMonthiversary(
            babyId: baby.id,
            index: i,
            title: l10n.monthiversary,
            body: l10n.monthiversaryBody(
              name,
              monthiversaryMonths(baby.birthDate, at),
            ),
            at: at,
          );
        }
      }
    }
  }
}
