import 'package:hive/hive.dart';

enum InventoryKind { diaper, wipes }

int defaultLowThreshold(InventoryKind kind) {
  return switch (kind) {
    InventoryKind.diaper => 12,
    InventoryKind.wipes => 20,
  };
}

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.kind,
    required this.quantity,
    required this.lowThreshold,
    required this.updatedAt,
    this.label = '',
    this.babyId = '',
  });

  final String id;
  final InventoryKind kind;
  final String label;
  final int quantity;
  final int lowThreshold;
  final DateTime updatedAt;
  final String babyId;

  bool get isLow => quantity <= lowThreshold;

  InventoryItem copyWith({
    String? id,
    InventoryKind? kind,
    String? label,
    int? quantity,
    int? lowThreshold,
    DateTime? updatedAt,
    String? babyId,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      quantity: quantity ?? this.quantity,
      lowThreshold: lowThreshold ?? this.lowThreshold,
      updatedAt: updatedAt ?? this.updatedAt,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InventoryItem &&
            id == other.id &&
            kind == other.kind &&
            label == other.label &&
            quantity == other.quantity &&
            lowThreshold == other.lowThreshold &&
            updatedAt == other.updatedAt &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    label,
    quantity,
    lowThreshold,
    updatedAt,
    babyId,
  );
}

class InventoryItemAdapter extends TypeAdapter<InventoryItem> {
  @override
  final int typeId = 19;

  @override
  InventoryItem read(BinaryReader reader) {
    return InventoryItem(
      id: reader.readString(),
      kind: InventoryKind.values[reader.readByte()],
      label: reader.readString(),
      quantity: reader.readInt(),
      lowThreshold: reader.readInt(),
      updatedAt: reader.read() as DateTime,
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, InventoryItem obj) {
    writer
      ..writeString(obj.id)
      ..writeByte(obj.kind.index)
      ..writeString(obj.label)
      ..writeInt(obj.quantity)
      ..writeInt(obj.lowThreshold)
      ..write(obj.updatedAt)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InventoryItemAdapter && typeId == other.typeId;
}
