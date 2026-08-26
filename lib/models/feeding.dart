import 'package:hive/hive.dart';

enum FeedingKind { breast, bottle }

enum BreastSide { left, right, both, none }

class Feeding {
  const Feeding({
    required this.id,
    required this.kind,
    required this.side,
    required this.durationSeconds,
    this.quantityMl,
    required this.at,
    this.notes = '',
  });

  final String id;
  final FeedingKind kind;
  final BreastSide side;
  final int durationSeconds;
  final int? quantityMl;
  final DateTime at;
  final String notes;

  Feeding copyWith({
    String? id,
    FeedingKind? kind,
    BreastSide? side,
    int? durationSeconds,
    int? quantityMl,
    DateTime? at,
    String? notes,
  }) {
    return Feeding(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      side: side ?? this.side,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      quantityMl: quantityMl ?? this.quantityMl,
      at: at ?? this.at,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Feeding &&
            id == other.id &&
            kind == other.kind &&
            side == other.side &&
            durationSeconds == other.durationSeconds &&
            quantityMl == other.quantityMl &&
            at == other.at &&
            notes == other.notes;
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    side,
    durationSeconds,
    quantityMl,
    at,
    notes,
  );
}

class FeedingAdapter extends TypeAdapter<Feeding> {
  @override
  final int typeId = 0;

  @override
  Feeding read(BinaryReader reader) {
    return Feeding(
      id: reader.readString(),
      kind: FeedingKind.values[reader.readByte()],
      side: BreastSide.values[reader.readByte()],
      durationSeconds: reader.readInt(),
      quantityMl: reader.read() as int?,
      at: reader.read() as DateTime,
      notes: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, Feeding obj) {
    writer
      ..writeString(obj.id)
      ..writeByte(obj.kind.index)
      ..writeByte(obj.side.index)
      ..writeInt(obj.durationSeconds)
      ..write(obj.quantityMl)
      ..write(obj.at)
      ..writeString(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FeedingAdapter && typeId == other.typeId;
}
