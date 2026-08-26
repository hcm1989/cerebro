import 'package:hive/hive.dart';

class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.ml,
    required this.at,
  });

  final String id;
  final int ml;
  final DateTime at;

  WaterEntry copyWith({
    String? id,
    int? ml,
    DateTime? at,
  }) {
    return WaterEntry(
      id: id ?? this.id,
      ml: ml ?? this.ml,
      at: at ?? this.at,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WaterEntry &&
            id == other.id &&
            ml == other.ml &&
            at == other.at;
  }

  @override
  int get hashCode => Object.hash(id, ml, at);
}

class WaterEntryAdapter extends TypeAdapter<WaterEntry> {
  @override
  final int typeId = 4;

  @override
  WaterEntry read(BinaryReader reader) {
    return WaterEntry(
      id: reader.readString(),
      ml: reader.readInt(),
      at: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WaterEntry obj) {
    writer
      ..writeString(obj.id)
      ..writeInt(obj.ml)
      ..write(obj.at);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterEntryAdapter && typeId == other.typeId;
}
