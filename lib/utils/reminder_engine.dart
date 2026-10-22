import '../models/appointment.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/reminder.dart';
import '../models/reminder_settings.dart';
import '../models/sleep_session.dart';
import '../models/vaccine.dart';
import '../models/weight_entry.dart';
import 'date_utils.dart';
import 'night_quiet_window.dart';

enum FeedingHideReason {
  shown,
  disabled,
  noFeedings,
  lastFeedTooRecent,
  dismissed,
  snoozed,
  nightSleep,
  nightWindow,
}

class FeedingBannerStatus {
  const FeedingBannerStatus({
    required this.reason,
    this.hoursLabel,
    this.reminder,
  });

  final FeedingHideReason reason;
  final String? hoursLabel;
  final AppReminder? reminder;

  bool get showBanner => reason == FeedingHideReason.shown;
}

class ReminderEngine {
  static List<AppReminder> evaluate({
    required List<Feeding> feedings,
    required List<WeightEntry> babyWeights,
    required List<Medication> medications,
    required ReminderSettings settings,
    required DateTime now,
    List<Vaccine> vaccines = const [],
    List<Appointment> appointments = const [],
    List<SleepSession> sleeps = const [],
    int? quietStartMinutes,
    int? quietEndMinutes,
  }) {
    final reminders = <AppReminder>[];
    final snoozed = settings.isSnoozedAt(now);
    final quietStart =
        quietStartMinutes ?? settings.quietHoursStartMinutes;
    final quietEnd = quietEndMinutes ?? settings.quietHoursEndMinutes;

    if (!snoozed) {
      final feeding = _feedingDue(
        feedings,
        settings,
        now,
        sleeps: sleeps,
        quietStartMinutes: quietStart,
        quietEndMinutes: quietEnd,
      );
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
    DateTime now, {
    List<SleepSession> sleeps = const [],
    int quietStartMinutes = NightQuietWindow.fallbackStartMinutes,
    int quietEndMinutes = NightQuietWindow.fallbackEndMinutes,
  }) {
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

    if (settings.suppressNightFeedingReminders) {
      final window = NightQuietWindow(
        startMinutes: quietStartMinutes,
        endMinutes: quietEndMinutes,
        patternStartMinutes: quietStartMinutes,
        patternEndMinutes: quietEndMinutes,
        fromData: false,
      );
      if (window.isNightQuiet(now: now, sleeps: sleeps)) {
        return null;
      }
    }

    return AppReminder(
      id: 'feedingDue',
      kind: ReminderKind.feedingDue,
      hoursLabel: hoursLabel(age),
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

  static String hoursLabel(Duration age) {
    final hours = age.inHours;
    final minutes = age.inMinutes.remainder(60).toString().padLeft(2, '0');
    return '${hours}h ${minutes}m';
  }

  static FeedingBannerStatus feedingStatus({
    required List<Feeding> feedings,
    required ReminderSettings settings,
    required DateTime now,
    List<SleepSession> sleeps = const [],
    int? quietStartMinutes,
    int? quietEndMinutes,
  }) {
    if (!settings.feedingReminderEnabled) {
      return const FeedingBannerStatus(reason: FeedingHideReason.disabled);
    }
    if (feedings.isEmpty) {
      return const FeedingBannerStatus(reason: FeedingHideReason.noFeedings);
    }
    var last = feedings.first;
    for (final feeding in feedings) {
      if (feeding.at.isAfter(last.at)) last = feeding;
    }
    final age = now.difference(last.at);
    final label = hoursLabel(age);
    final threshold = Duration(
      milliseconds: (settings.feedingReminderHours * 3600 * 1000).round(),
    );
    if (age < threshold) {
      return FeedingBannerStatus(
        reason: FeedingHideReason.lastFeedTooRecent,
        hoursLabel: label,
      );
    }
    if (settings.dismissedFeedingAtMillis == last.at.millisecondsSinceEpoch ||
        (settings.dismissedFeedingId != null &&
            settings.dismissedFeedingId == last.id)) {
      return FeedingBannerStatus(
        reason: FeedingHideReason.dismissed,
        hoursLabel: label,
      );
    }
    if (settings.isSnoozedAt(now)) {
      return FeedingBannerStatus(
        reason: FeedingHideReason.snoozed,
        hoursLabel: label,
      );
    }
    final window = NightQuietWindow(
      startMinutes: quietStartMinutes ?? settings.quietHoursStartMinutes,
      endMinutes: quietEndMinutes ?? settings.quietHoursEndMinutes,
      patternStartMinutes: quietStartMinutes ?? settings.quietHoursStartMinutes,
      patternEndMinutes: quietEndMinutes ?? settings.quietHoursEndMinutes,
      fromData: false,
    );
    final quiet = window.nightQuietCause(
      now: now,
      sleeps: sleeps,
      quietEnabled: settings.suppressNightFeedingReminders,
    );
    if (quiet == NightQuietCause.nightSleep) {
      return FeedingBannerStatus(
        reason: FeedingHideReason.nightSleep,
        hoursLabel: label,
      );
    }
    if (quiet == NightQuietCause.window) {
      return FeedingBannerStatus(
        reason: FeedingHideReason.nightWindow,
        hoursLabel: label,
      );
    }
    final reminder = _feedingDue(
      feedings,
      settings,
      now,
      sleeps: sleeps,
      quietStartMinutes: window.startMinutes,
      quietEndMinutes: window.endMinutes,
    );
    return FeedingBannerStatus(
      reason: FeedingHideReason.shown,
      hoursLabel: label,
      reminder: reminder,
    );
  }
}
