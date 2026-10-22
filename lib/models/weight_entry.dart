import 'package:hive/hive.dart';

enum WeightSubject { baby, mother }

class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.kg,
    required this.subject,
    required this.date,
    this.babyId = '',
  });

  final String id;
  final double kg;
  final WeightSubject subject;
  final DateTime date;
  final String babyId;

  WeightEntry copyWith({
    String? id,
    double? kg,
    WeightSubject? subject,
    DateTime? date,
    String? babyId,
  }) {
    return WeightEntry(
      id: id ?? this.id,
      kg: kg ?? this.kg,
      subject: subject ?? this.subject,
      date: date ?? this.date,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeightEntry &&
            id == other.id &&
            kg == other.kg &&
            subject == other.subject &&
            date == other.date &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, kg, subject, date, babyId);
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
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, WeightEntry obj) {
    writer
      ..writeString(obj.id)
      ..writeDouble(obj.kg)
      ..writeByte(obj.subject.index)
      ..write(obj.date)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeightEntryAdapter && typeId == other.typeId;
}
