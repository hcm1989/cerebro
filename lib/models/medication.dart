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
  });

  final String id;
  final String name;
  final double dose;
  final DoseUnit unit;
  final String reason;
  final DateTime at;
  final DateTime? nextDoseAt;
  final String notes;

  Medication copyWith({
    String? id,
    String? name,
    double? dose,
    DoseUnit? unit,
    String? reason,
    DateTime? at,
    Object? nextDoseAt = _unset,
    String? notes,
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
            notes == other.notes;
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
  );
}

class MedicationAdapter extends TypeAdapter<Medication> {
  @override
  final int typeId = 7;

  @override
  Medication read(BinaryReader reader) {
    return Medication(
      id: reader.readString(),
      name: reader.readString(),
      dose: reader.readDouble(),
      unit: DoseUnit.values[reader.readByte()],
      reason: reader.readString(),
      at: reader.read() as DateTime,
      nextDoseAt: reader.read() as DateTime?,
      notes: reader.readString(),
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
      ..writeString(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicationAdapter && typeId == other.typeId;
}
