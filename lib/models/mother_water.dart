import 'package:hive/hive.dart';

/// Mother water; not baby WaterEntry.
class MotherWater {
  const MotherWater({
    required this.id,
    required this.ml,
    required this.at,
  });

  final String id;
  final int ml;
  final DateTime at;

  MotherWater copyWith({
    String? id,
    int? ml,
    DateTime? at,
  }) {
    return MotherWater(
      id: id ?? this.id,
      ml: ml ?? this.ml,
      at: at ?? this.at,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MotherWater &&
            id == other.id &&
            ml == other.ml &&
            at == other.at;
  }

  @override
  int get hashCode => Object.hash(id, ml, at);
}

class MotherWaterAdapter extends TypeAdapter<MotherWater> {
  @override
  final int typeId = 14;

  @override
  MotherWater read(BinaryReader reader) {
    return MotherWater(
      id: reader.readString(),
      ml: reader.readInt(),
      at: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MotherWater obj) {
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
      other is MotherWaterAdapter && typeId == other.typeId;
}
