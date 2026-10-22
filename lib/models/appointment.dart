import 'package:hive/hive.dart';

class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.at,
    this.place = '',
    this.notes = '',
    this.reminderOn = true,
    this.babyId = '',
  });

  final String id;
  final String title;
  final DateTime at;
  final String place;
  final String notes;
  final bool reminderOn;
  final String babyId;

  Appointment copyWith({
    String? id,
    String? title,
    DateTime? at,
    String? place,
    String? notes,
    bool? reminderOn,
    String? babyId,
  }) {
    return Appointment(
      id: id ?? this.id,
      title: title ?? this.title,
      at: at ?? this.at,
      place: place ?? this.place,
      notes: notes ?? this.notes,
      reminderOn: reminderOn ?? this.reminderOn,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Appointment &&
            id == other.id &&
            title == other.title &&
            at == other.at &&
            place == other.place &&
            notes == other.notes &&
            reminderOn == other.reminderOn &&
            babyId == other.babyId;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, at, place, notes, reminderOn, babyId);
}

class AppointmentAdapter extends TypeAdapter<Appointment> {
  @override
  final int typeId = 11;

  @override
  Appointment read(BinaryReader reader) {
    return Appointment(
      id: reader.readString(),
      title: reader.readString(),
      at: reader.read() as DateTime,
      place: reader.readString(),
      notes: reader.readString(),
      reminderOn: reader.readBool(),
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, Appointment obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..write(obj.at)
      ..writeString(obj.place)
      ..writeString(obj.notes)
      ..writeBool(obj.reminderOn)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentAdapter && typeId == other.typeId;
}
