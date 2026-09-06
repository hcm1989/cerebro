import '../models/medication.dart';

const kMedicationReminderPayloadPrefix = 'medication:';

int reminderMinutesFromClock(int hour, int minute) {
  final h = hour.clamp(0, 23);
  final m = minute.clamp(0, 59);
  return h * 60 + m;
}

({int hour, int minute}) reminderClock(int minutesFromMidnight) {
  final clamped = minutesFromMidnight.clamp(0, 24 * 60 - 1);
  return (hour: clamped ~/ 60, minute: clamped % 60);
}

/// Next local occurrence of [minutesFromMidnight]. If that time has already
/// passed today, returns tomorrow.
DateTime nextDailyOccurrence(int minutesFromMidnight, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final clock = reminderClock(minutesFromMidnight);
  var at = DateTime(n.year, n.month, n.day, clock.hour, clock.minute);
  if (!at.isAfter(n)) {
    at = at.add(const Duration(days: 1));
  }
  return at;
}

String medicationReminderPayload(String id) =>
    '$kMedicationReminderPayloadPrefix$id';

String? medicationIdFromPayload(String? payload) {
  if (payload == null ||
      !payload.startsWith(kMedicationReminderPayloadPrefix)) {
    return null;
  }
  final id = payload.substring(kMedicationReminderPayloadPrefix.length);
  return id.isEmpty ? null : id;
}

String medicationReminderBody(Medication med, {required bool portuguese}) {
  final dose = _formatDose(med.dose, portuguese: portuguese);
  final unit = switch (med.unit) {
    DoseUnit.ml => 'ml',
    DoseUnit.mg => 'mg',
    DoseUnit.drops => portuguese ? 'gotas' : 'drops',
  };
  return '${med.name} $dose $unit';
}

String _formatDose(double dose, {required bool portuguese}) {
  if (dose == dose.roundToDouble()) return dose.toInt().toString();
  final raw = dose.toString();
  return portuguese ? raw.replaceAll('.', ',') : raw;
}
