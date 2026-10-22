import 'package:hive/hive.dart';

class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.ml,
    required this.at,
    this.babyId = '',
  });

  final String id;
  final int ml;
  final DateTime at;
  final String babyId;

  WaterEntry copyWith({
    String? id,
    int? ml,
    DateTime? at,
    String? babyId,
  }) {
    return WaterEntry(
      id: id ?? this.id,
      ml: ml ?? this.ml,
      at: at ?? this.at,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WaterEntry &&
            id == other.id &&
            ml == other.ml &&
            at == other.at &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, ml, at, babyId);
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
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, WaterEntry obj) {
    writer
      ..writeString(obj.id)
      ..writeInt(obj.ml)
      ..write(obj.at)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterEntryAdapter && typeId == other.typeId;
}
