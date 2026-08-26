import 'package:hive/hive.dart';

enum WeightSubject { baby, mother }

class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.kg,
    required this.subject,
    required this.date,
  });

  final String id;
  final double kg;
  final WeightSubject subject;
  final DateTime date;

  WeightEntry copyWith({
    String? id,
    double? kg,
    WeightSubject? subject,
    DateTime? date,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      kg: kg ?? this.kg,
      subject: subject ?? this.subject,
      date: date ?? this.date,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeightEntry &&
            id == other.id &&
            kg == other.kg &&
            subject == other.subject &&
            date == other.date;
  }

  @override
  int get hashCode => Object.hash(id, kg, subject, date);
}

class WeightEntryAdapter extends TypeAdapter<WeightEntry> {
  @override
  final int typeId = 3;

  @override
  WeightEntry read(BinaryReader reader) {
    return WeightEntry(
      id: reader.readString(),
      kg: reader.readDouble(),
      subject: WeightSubject.values[reader.readByte()],
      date: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WeightEntry obj) {
    writer
      ..writeString(obj.id)
      ..writeDouble(obj.kg)
      ..writeByte(obj.subject.index)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeightEntryAdapter && typeId == other.typeId;
}
