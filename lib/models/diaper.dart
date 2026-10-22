import 'package:hive/hive.dart';

enum DiaperKind { wet, dirty, both }

class Diaper {
  const Diaper({
    required this.id,
    required this.kind,
    required this.at,
    this.wipesUsed = 1,
    this.babyId = '',
  });

  final String id;
  final DiaperKind kind;
  final DateTime at;

  /// Wipes used for this change. Old records without the field read as 1.
  final int wipesUsed;
  final String babyId;

  Diaper copyWith({
    String? id,
    DiaperKind? kind,
    DateTime? at,
    int? wipesUsed,
    String? babyId,
  }) {
    return Diaper(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      at: at ?? this.at,
      wipesUsed: wipesUsed ?? this.wipesUsed,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Diaper &&
            id == other.id &&
            kind == other.kind &&
            at == other.at &&
            wipesUsed == other.wipesUsed &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, kind, at, wipesUsed, babyId);
}

class DiaperAdapter extends TypeAdapter<Diaper> {
  @override
  final int typeId = 2;

  @override
  Diaper read(BinaryReader reader) {
    final id = reader.readString();
    final kind = DiaperKind.values[reader.readByte()];
    final at = reader.read() as DateTime;
    var wipesUsed = 1;
    if (reader.availableBytes > 0) {
      wipesUsed = reader.readInt();
    }
    if (wipesUsed < 0) wipesUsed = 0;
    var babyId = '';
    if (reader.availableBytes > 0) {
      babyId = reader.readString();
    }
    return Diaper(
      id: id,
      kind: kind,
      at: at,
      wipesUsed: wipesUsed,
      babyId: babyId,
    );
  }

  @override
  void write(BinaryWriter writer, Diaper obj) {
    writer
      ..writeString(obj.id)
      ..writeByte(obj.kind.index)
      ..write(obj.at)
      ..writeInt(obj.wipesUsed < 0 ? 0 : obj.wipesUsed)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DiaperAdapter && typeId == other.typeId;
}
