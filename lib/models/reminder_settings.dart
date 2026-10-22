import '../utils/date_utils.dart';
import '../utils/night_quiet_window.dart';

enum QuietHoursMode { auto, manual }

class ReminderSettings {
  const ReminderSettings({
    this.feedingReminderEnabled = true,
    this.feedingReminderHours = 3.0,
    this.weighReminderEnabled = true,
    this.weighReminderDays = 7,
    this.notificationsEnabled = false,
    this.quietHoursMode = QuietHoursMode.auto,
    this.quietHoursStartMinutes = NightQuietWindow.fallbackStartMinutes,
    this.quietHoursEndMinutes = NightQuietWindow.fallbackEndMinutes,
    this.learnedNightStartMinutes,
    this.learnedNightEndMinutes,
    this.suppressNightFeedingReminders = true,
    this.snoozeUntil,
    this.dismissedFeedingAtMillis,
    this.dismissedWeightDateMillis,
    this.dismissedFeedingId,
    this.dismissedWeightId,
    this.dismissedMedicationId,
    this.dismissedMedicationAtMillis,
    this.monthiversaryEnabled = true,
    this.birthdayReminderEnabled = true,
    this.dismissedAnniversaryBabyId,
    this.dismissedAnniversaryDateMillis,
  });

  final bool feedingReminderEnabled;
  final double feedingReminderHours;
  final bool weighReminderEnabled;
  final int weighReminderDays;
  final bool notificationsEnabled;
  final QuietHoursMode quietHoursMode;
  final int quietHoursStartMinutes;
  final int quietHoursEndMinutes;
  final int? learnedNightStartMinutes;
  final int? learnedNightEndMinutes;
  final bool suppressNightFeedingReminders;
  final DateTime? snoozeUntil;
  final int? dismissedFeedingAtMillis;
  final int? dismissedWeightDateMillis;
  final String? dismissedFeedingId;
  final String? dismissedWeightId;
  final String? dismissedMedicationId;
  final int? dismissedMedicationAtMillis;
  final bool monthiversaryEnabled;
  final bool birthdayReminderEnabled;
  final String? dismissedAnniversaryBabyId;
  final int? dismissedAnniversaryDateMillis;

  int get quietHoursStart =>
      NightQuietWindow.wrapMinutes(quietHoursStartMinutes) ~/ 60;
  int get quietHoursEnd =>
      NightQuietWindow.wrapMinutes(quietHoursEndMinutes) ~/ 60;

  bool get isAutoQuietHours => quietHoursMode == QuietHoursMode.auto;

  bool isSnoozedAt(DateTime now) {
    return snoozeUntil != null && snoozeUntil!.isAfter(now);
  }

  ReminderSettings copyWith({
    bool? feedingReminderEnabled,
    double? feedingReminderHours,
    bool? weighReminderEnabled,
    int? weighReminderDays,
    bool? notificationsEnabled,
    QuietHoursMode? quietHoursMode,
    int? quietHoursStartMinutes,
    int? quietHoursEndMinutes,
    int? learnedNightStartMinutes,
    int? learnedNightEndMinutes,
    bool? suppressNightFeedingReminders,
    DateTime? snoozeUntil,
    int? dismissedFeedingAtMillis,
    int? dismissedWeightDateMillis,
    String? dismissedFeedingId,
    String? dismissedWeightId,
    String? dismissedMedicationId,
    int? dismissedMedicationAtMillis,
    bool? monthiversaryEnabled,
    bool? birthdayReminderEnabled,
    String? dismissedAnniversaryBabyId,
    int? dismissedAnniversaryDateMillis,
  }) {
    return ReminderSettings(
      feedingReminderEnabled:
          feedingReminderEnabled ?? this.feedingReminderEnabled,
      feedingReminderHours: feedingReminderHours ?? this.feedingReminderHours,
      weighReminderEnabled: weighReminderEnabled ?? this.weighReminderEnabled,
      weighReminderDays: weighReminderDays ?? this.weighReminderDays,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      quietHoursMode: quietHoursMode ?? this.quietHoursMode,
      quietHoursStartMinutes:
          quietHoursStartMinutes ?? this.quietHoursStartMinutes,
      quietHoursEndMinutes: quietHoursEndMinutes ?? this.quietHoursEndMinutes,
      learnedNightStartMinutes:
          learnedNightStartMinutes ?? this.learnedNightStartMinutes,
      learnedNightEndMinutes:
          learnedNightEndMinutes ?? this.learnedNightEndMinutes,
      suppressNightFeedingReminders: suppressNightFeedingReminders ??
          this.suppressNightFeedingReminders,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      dismissedFeedingAtMillis:
          dismissedFeedingAtMillis ?? this.dismissedFeedingAtMillis,
      dismissedWeightDateMillis:
          dismissedWeightDateMillis ?? this.dismissedWeightDateMillis,
      dismissedFeedingId: dismissedFeedingId ?? this.dismissedFeedingId,
      dismissedWeightId: dismissedWeightId ?? this.dismissedWeightId,
      dismissedMedicationId:
          dismissedMedicationId ?? this.dismissedMedicationId,
      dismissedMedicationAtMillis:
          dismissedMedicationAtMillis ?? this.dismissedMedicationAtMillis,
      monthiversaryEnabled: monthiversaryEnabled ?? this.monthiversaryEnabled,
      birthdayReminderEnabled:
          birthdayReminderEnabled ?? this.birthdayReminderEnabled,
      dismissedAnniversaryBabyId:
          dismissedAnniversaryBabyId ?? this.dismissedAnniversaryBabyId,
      dismissedAnniversaryDateMillis:
          dismissedAnniversaryDateMillis ?? this.dismissedAnniversaryDateMillis,
    );
  }

  bool isAnniversaryDismissed(String babyId, DateTime day) {
    if (dismissedAnniversaryBabyId != babyId) return false;
    final millis = dismissedAnniversaryDateMillis;
    if (millis == null) return false;
    return millis == startOfLocalDay(day).millisecondsSinceEpoch;
  }
}
