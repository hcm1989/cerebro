import 'package:hive/hive.dart';

enum FeedingKind { breast, bottle, soup, fruit }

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
    this.babyId = '',
  });

  final String id;
  final FeedingKind kind;
  final BreastSide side;
  final int durationSeconds;
  final int? quantityMl;
  final DateTime at;
  final String notes;
  final String babyId;

  /// Bottle millilitres. Breast is always 0.
  /// Formula stock turns these into powder grams on save, edit, and delete.
  int get formulaMl {
    if (kind != FeedingKind.bottle) return 0;
    final ml = quantityMl;
    if (ml == null || ml <= 0) return 0;
    return ml;
  }

  Feeding copyWith({
    String? id,
    FeedingKind? kind,
    BreastSide? side,
    int? durationSeconds,
    int? quantityMl,
    DateTime? at,
    String? notes,
    String? babyId,
  }) {
    return Feeding(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      side: side ?? this.side,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      quantityMl: quantityMl ?? this.quantityMl,
      at: at ?? this.at,
      notes: notes ?? this.notes,
      babyId: babyId ?? this.babyId,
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
            notes == other.notes &&
            babyId == other.babyId;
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
    babyId,
  );
}

class FeedingAdapter extends TypeAdapter<Feeding> {
  @override
  final int typeId = 0;

  @override
  Feeding read(BinaryReader reader) {
    final feeding = Feeding(
      id: reader.readString(),
      kind: FeedingKind.values[reader.readByte()],
      side: BreastSide.values[reader.readByte()],
      durationSeconds: reader.readInt(),
      quantityMl: reader.read() as int?,
      at: reader.read() as DateTime,
      notes: reader.readString(),
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
    return feeding;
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
      ..writeString(obj.notes)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedingAdapter && typeId == other.typeId;
}
