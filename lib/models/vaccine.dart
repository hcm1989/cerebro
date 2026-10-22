import 'package:hive/hive.dart';

const _unset = Object();

class Vaccine {
  const Vaccine({
    required this.id,
    required this.name,
    required this.scheduledDate,
    this.givenDate,
    this.notes = '',
    this.reminderOn = true,
    this.babyId = '',
  });

  final String id;
  final String name;
  final DateTime scheduledDate;
  final DateTime? givenDate;
  final String notes;
  final bool reminderOn;
  final String babyId;

  bool get isGiven => givenDate != null;

  Vaccine copyWith({
    String? id,
    String? name,
    DateTime? scheduledDate,
    Object? givenDate = _unset,
    String? notes,
    bool? reminderOn,
    String? babyId,
  }) {
    return Vaccine(
      id: id ?? this.id,
      name: name ?? this.name,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      givenDate: identical(givenDate, _unset)
          ? this.givenDate
          : givenDate as DateTime?,
      notes: notes ?? this.notes,
      reminderOn: reminderOn ?? this.reminderOn,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Vaccine &&
            id == other.id &&
            name == other.name &&
            scheduledDate == other.scheduledDate &&
            givenDate == other.givenDate &&
            notes == other.notes &&
            reminderOn == other.reminderOn &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    scheduledDate,
    givenDate,
    notes,
    reminderOn,
    babyId,
  );
}

class VaccineAdapter extends TypeAdapter<Vaccine> {
  @override
  final int typeId = 10;

  @override
  Vaccine read(BinaryReader reader) {
    return Vaccine(
      id: reader.readString(),
      name: reader.readString(),
      scheduledDate: reader.read() as DateTime,
      givenDate: reader.read() as DateTime?,
      notes: reader.readString(),
      reminderOn: reader.readBool(),
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, Vaccine obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..write(obj.scheduledDate)
      ..write(obj.givenDate)
      ..writeString(obj.notes)
      ..writeBool(obj.reminderOn)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VaccineAdapter && typeId == other.typeId;
}
