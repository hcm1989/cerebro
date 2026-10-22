import 'package:hive/hive.dart';

const _unset = Object();

enum DoseUnit { ml, mg, drops }

class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.unit,
    required this.reason,
    required this.at,
    this.nextDoseAt,
    this.notes = '',
    this.reminderEnabled = false,
    this.reminderMinutes,
    this.repeatDaily = true,
    this.reminderId,
    this.babyId = '',
  });

  final String id;
  final String name;
  final double dose;
  final DoseUnit unit;
  final String reason;
  final DateTime at;
  final DateTime? nextDoseAt;
  final String notes;

  /// Daily reminder is independent of the logged [at] dose time.
  final bool reminderEnabled;

  /// Minutes from local midnight. Null when the reminder is off.
  final int? reminderMinutes;
  final bool repeatDaily;
  final int? reminderId;
  final String babyId;

  Medication copyWith({
    String? id,
    String? name,
    double? dose,
    DoseUnit? unit,
    String? reason,
    DateTime? at,
    Object? nextDoseAt = _unset,
    String? notes,
    bool? reminderEnabled,
    Object? reminderMinutes = _unset,
    bool? repeatDaily,
    Object? reminderId = _unset,
    String? babyId,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      unit: unit ?? this.unit,
      reason: reason ?? this.reason,
      at: at ?? this.at,
      nextDoseAt: identical(nextDoseAt, _unset)
          ? this.nextDoseAt
          : nextDoseAt as DateTime?,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: identical(reminderMinutes, _unset)
          ? this.reminderMinutes
          : reminderMinutes as int?,
      repeatDaily: repeatDaily ?? this.repeatDaily,
      reminderId: identical(reminderId, _unset)
          ? this.reminderId
          : reminderId as int?,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Medication &&
            id == other.id &&
            name == other.name &&
            dose == other.dose &&
            unit == other.unit &&
            reason == other.reason &&
            at == other.at &&
            nextDoseAt == other.nextDoseAt &&
            notes == other.notes &&
            reminderEnabled == other.reminderEnabled &&
            reminderMinutes == other.reminderMinutes &&
            repeatDaily == other.repeatDaily &&
            reminderId == other.reminderId &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dose,
    unit,
    reason,
    at,
    nextDoseAt,
    notes,
    reminderEnabled,
    reminderMinutes,
    repeatDaily,
    reminderId,
    babyId,
  );
}

class MedicationAdapter extends TypeAdapter<Medication> {
  @override
  final int typeId = 7;

  @override
  Medication read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final dose = reader.readDouble();
    final unit = DoseUnit.values[reader.readByte()];
    final reason = reader.readString();
    final at = reader.read() as DateTime;
    final nextDoseAt = reader.read() as DateTime?;
    final notes = reader.readString();
    var reminderEnabled = false;
    int? reminderMinutes;
    var repeatDaily = true;
    int? reminderId;
    if (reader.availableBytes > 0) {
      reminderEnabled = reader.readBool();
      reminderMinutes = reader.read() as int?;
      repeatDaily = reader.readBool();
      reminderId = reader.read() as int?;
    }
    var babyId = '';
    if (reader.availableBytes > 0) {
      babyId = reader.readString();
    }
    return Medication(
      id: id,
      name: name,
      dose: dose,
      unit: unit,
      reason: reason,
      at: at,
      nextDoseAt: nextDoseAt,
      notes: notes,
      reminderEnabled: reminderEnabled,
      reminderMinutes: reminderMinutes,
      repeatDaily: repeatDaily,
      reminderId: reminderId,
      babyId: babyId,
    );
  }

  @override
  void write(BinaryWriter writer, Medication obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeDouble(obj.dose)
      ..writeByte(obj.unit.index)
      ..writeString(obj.reason)
      ..write(obj.at)
      ..write(obj.nextDoseAt)
      ..writeString(obj.notes)
      ..writeBool(obj.reminderEnabled)
      ..write(obj.reminderMinutes)
      ..writeBool(obj.repeatDaily)
      ..write(obj.reminderId)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicationAdapter && typeId == other.typeId;
}
