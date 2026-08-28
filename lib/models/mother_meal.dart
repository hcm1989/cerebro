import 'package:hive/hive.dart';

const _unset = Object();

enum MealType { breakfast, lunch, dinner, snack }

class MotherMeal {
  const MotherMeal({
    required this.id,
    required this.at,
    required this.description,
    this.kcal,
    required this.mealType,
  });

  final String id;
  final DateTime at;
  final String description;
  final int? kcal;
  final MealType mealType;

  MotherMeal copyWith({
    String? id,
    DateTime? at,
    String? description,
    Object? kcal = _unset,
    MealType? mealType,
  }) {
    return MotherMeal(
      id: id ?? this.id,
      at: at ?? this.at,
      description: description ?? this.description,
      kcal: identical(kcal, _unset) ? this.kcal : kcal as int?,
      mealType: mealType ?? this.mealType,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MotherMeal &&
            id == other.id &&
            at == other.at &&
            description == other.description &&
            kcal == other.kcal &&
            mealType == other.mealType;
  }

  @override
  int get hashCode => Object.hash(id, at, description, kcal, mealType);
}

class MotherMealAdapter extends TypeAdapter<MotherMeal> {
  @override
  final int typeId = 13;

  @override
  MotherMeal read(BinaryReader reader) {
    return MotherMeal(
      id: reader.readString(),
      at: reader.read() as DateTime,
      description: reader.readString(),
      kcal: reader.read() as int?,
      mealType: MealType.values[reader.readByte()],
    );
  }

  @override
  void write(BinaryWriter writer, MotherMeal obj) {
    writer
      ..writeString(obj.id)
      ..write(obj.at)
      ..writeString(obj.description)
      ..write(obj.kcal)
      ..writeByte(obj.mealType.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotherMealAdapter && typeId == other.typeId;
}
