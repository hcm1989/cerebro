import 'package:hive/hive.dart';

enum SolidFoodGroup { vegetable, fruit, cereal, protein, yogurt, other }

enum SolidTexture { puree, thicker, pieces }

enum SolidReaction { accepted, refused, reaction }

enum SolidAmountUnit { ml, spoons }

/// One solid-food tasting. Hive typeId 22, box `solid_foods`.
/// Not medical advice. Does not touch formula stock.
class SolidFood {
  const SolidFood({
    required this.id,
    required this.food,
    required this.group,
    required this.texture,
    this.amount,
    this.amountUnit = SolidAmountUnit.ml,
    required this.reaction,
    this.notes = '',
    required this.at,
    this.babyId = '',
  });

  final String id;
  final String food;
  final SolidFoodGroup group;
  final SolidTexture texture;
  final int? amount;
  final SolidAmountUnit amountUnit;
  final SolidReaction reaction;
  final String notes;
  final DateTime at;
  final String babyId;

  SolidFood copyWith({
    String? id,
    String? food,
    SolidFoodGroup? group,
    SolidTexture? texture,
    int? amount,
    bool clearAmount = false,
    SolidAmountUnit? amountUnit,
    SolidReaction? reaction,
    String? notes,
    DateTime? at,
    String? babyId,
  }) {
    return SolidFood(
      id: id ?? this.id,
      food: food ?? this.food,
      group: group ?? this.group,
      texture: texture ?? this.texture,
      amount: clearAmount ? null : (amount ?? this.amount),
      amountUnit: amountUnit ?? this.amountUnit,
      reaction: reaction ?? this.reaction,
      notes: notes ?? this.notes,
      at: at ?? this.at,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SolidFood &&
            id == other.id &&
            food == other.food &&
            group == other.group &&
            texture == other.texture &&
            amount == other.amount &&
            amountUnit == other.amountUnit &&
            reaction == other.reaction &&
            notes == other.notes &&
            at == other.at &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    food,
    group,
    texture,
    amount,
    amountUnit,
    reaction,
    notes,
    at,
    babyId,
  );
}

class SolidFoodAdapter extends TypeAdapter<SolidFood> {
  @override
  final int typeId = 22;

  @override
  SolidFood read(BinaryReader reader) {
    return SolidFood(
      id: reader.readString(),
      food: reader.readString(),
      group: _enum(
        SolidFoodGroup.values,
        reader.readByte(),
        SolidFoodGroup.vegetable,
      ),
      texture: _enum(
        SolidTexture.values,
        reader.readByte(),
        SolidTexture.puree,
      ),
      amount: reader.read() as int?,
      amountUnit: _enum(
        SolidAmountUnit.values,
        reader.readByte(),
        SolidAmountUnit.ml,
      ),
      reaction: _enum(
        SolidReaction.values,
        reader.readByte(),
        SolidReaction.accepted,
      ),
      notes: reader.readString(),
      at: reader.read() as DateTime,
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, SolidFood obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.food)
      ..writeByte(obj.group.index)
      ..writeByte(obj.texture.index)
      ..write(obj.amount)
      ..writeByte(obj.amountUnit.index)
      ..writeByte(obj.reaction.index)
      ..writeString(obj.notes)
      ..write(obj.at)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SolidFoodAdapter && typeId == other.typeId;
}

T _enum<T>(List<T> values, int index, T fallback) {
  if (index < 0 || index >= values.length) return fallback;
  return values[index];
}
