import 'package:hive/hive.dart';

class HeightEntry {
  const HeightEntry({
    required this.id,
    required this.cm,
    required this.date,
    this.babyId = '',
  });

  final String id;
  final double cm;
  final DateTime date;
  final String babyId;

  HeightEntry copyWith({
    String? id,
    double? cm,
    DateTime? date,
    String? babyId,
  }) {
    return HeightEntry(
      id: id ?? this.id,
      cm: cm ?? this.cm,
      date: date ?? this.date,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HeightEntry &&
            id == other.id &&
            cm == other.cm &&
            date == other.date &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, cm, date, babyId);
}

class HeightEntryAdapter extends TypeAdapter<HeightEntry> {
  @override
  final int typeId = 12;

  @override
  HeightEntry read(BinaryReader reader) {
    return HeightEntry(
      id: reader.readString(),
      cm: reader.readDouble(),
      date: reader.read() as DateTime,
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, HeightEntry obj) {
    writer
      ..writeString(obj.id)
      ..writeDouble(obj.cm)
      ..write(obj.date)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HeightEntryAdapter && typeId == other.typeId;
}
