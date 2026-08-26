import 'package:hive/hive.dart';

enum DiaperKind { wet, dirty, both }

class Diaper {
  const Diaper({
    required this.id,
    required this.kind,
    required this.at,
  });

  final String id;
  final DiaperKind kind;
  final DateTime at;

  Diaper copyWith({
    String? id,
    DiaperKind? kind,
    DateTime? at,
  }) {
    return Diaper(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      at: at ?? this.at,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Diaper &&
            id == other.id &&
            kind == other.kind &&
            at == other.at;
  }

  @override
  int get hashCode => Object.hash(id, kind, at);
}

class DiaperAdapter extends TypeAdapter<Diaper> {
  @override
  final int typeId = 2;

  @override
  Diaper read(BinaryReader reader) {
    return Diaper(
      id: reader.readString(),
      kind: DiaperKind.values[reader.readByte()],
      at: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Diaper obj) {
    writer
      ..writeString(obj.id)
      ..writeByte(obj.kind.index)
      ..write(obj.at);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DiaperAdapter && typeId == other.typeId;
}
