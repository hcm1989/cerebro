enum ReminderKind {
  feedingDue,
  weighBaby,
  medicationDue,
  vaccineDue,
  appointmentDue,
}

class AppReminder {
  const AppReminder({
    required this.id,
    required this.kind,
    this.hoursLabel,
    this.relatedId,
    this.at,
    this.titleKey,
    this.message,
  });

  final String id;
  final ReminderKind kind;
  final String? hoursLabel;
  final String? relatedId;
  final DateTime? at;
  final String? titleKey;
  final String? message;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppReminder &&
            id == other.id &&
            kind == other.kind &&
            hoursLabel == other.hoursLabel &&
            relatedId == other.relatedId &&
            at == other.at &&
            titleKey == other.titleKey &&
            message == other.message;
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    hoursLabel,
    relatedId,
    at,
    titleKey,
    message,
  );
}
