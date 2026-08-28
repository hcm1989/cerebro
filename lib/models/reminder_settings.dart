class ReminderSettings {
  const ReminderSettings({
    this.feedingReminderEnabled = true,
    this.feedingReminderHours = 3.0,
    this.weighReminderEnabled = true,
    this.weighReminderDays = 7,
    this.notificationsEnabled = false,
    this.quietHoursStart = 22,
    this.quietHoursEnd = 7,
    this.snoozeUntil,
    this.dismissedFeedingAtMillis,
    this.dismissedWeightDateMillis,
    this.dismissedFeedingId,
    this.dismissedWeightId,
    this.dismissedMedicationId,
    this.dismissedMedicationAtMillis,
  });

  final bool feedingReminderEnabled;
  final double feedingReminderHours;
  final bool weighReminderEnabled;
  final int weighReminderDays;
  final bool notificationsEnabled;
  final int quietHoursStart;
  final int quietHoursEnd;
  final DateTime? snoozeUntil;
  final int? dismissedFeedingAtMillis;
  final int? dismissedWeightDateMillis;
  final String? dismissedFeedingId;
  final String? dismissedWeightId;
  final String? dismissedMedicationId;
  final int? dismissedMedicationAtMillis;

  bool isSnoozedAt(DateTime now) {
    return snoozeUntil != null && snoozeUntil!.isAfter(now);
  }

  ReminderSettings copyWith({
    bool? feedingReminderEnabled,
    double? feedingReminderHours,
    bool? weighReminderEnabled,
    int? weighReminderDays,
    bool? notificationsEnabled,
    int? quietHoursStart,
    int? quietHoursEnd,
    DateTime? snoozeUntil,
    int? dismissedFeedingAtMillis,
    int? dismissedWeightDateMillis,
    String? dismissedFeedingId,
    String? dismissedWeightId,
    String? dismissedMedicationId,
    int? dismissedMedicationAtMillis,
  }) {
    return ReminderSettings(
      feedingReminderEnabled:
          feedingReminderEnabled ?? this.feedingReminderEnabled,
      feedingReminderHours: feedingReminderHours ?? this.feedingReminderHours,
      weighReminderEnabled: weighReminderEnabled ?? this.weighReminderEnabled,
      weighReminderDays: weighReminderDays ?? this.weighReminderDays,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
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
    );
  }
}
