import 'package:hive/hive.dart';

enum CrecheMilkUnit { cans, grams }

/// Diapers, wipes, and optional milk left at daycare.
/// Hive typeId 25, box `creche_stock`. Not home inventory and not formula stock.
class CrecheStock {
  const CrecheStock({
    required this.id,
    this.diapers = 0,
    this.wipes = 0,
    this.milk = 0,
    this.milkUnit = CrecheMilkUnit.cans,
    this.babyId = '',
  });

  final String id;
  final int diapers;
  final int wipes;
  final int milk;
  final CrecheMilkUnit milkUnit;
  final String babyId;

  CrecheStock copyWith({
    String? id,
    int? diapers,
    int? wipes,
    int? milk,
    CrecheMilkUnit? milkUnit,
    String? babyId,
  }) {
    return CrecheStock(
      id: id ?? this.id,
      diapers: diapers ?? this.diapers,
      wipes: wipes ?? this.wipes,
      milk: milk ?? this.milk,
      milkUnit: milkUnit ?? this.milkUnit,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CrecheStock &&
            id == other.id &&
            diapers == other.diapers &&
            wipes == other.wipes &&
            milk == other.milk &&
            milkUnit == other.milkUnit &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, diapers, wipes, milk, milkUnit, babyId);
}

class CrecheStockAdapter extends TypeAdapter<CrecheStock> {
  @override
  final int typeId = 25;

  @override
  CrecheStock read(BinaryReader reader) {
    return CrecheStock(
      id: reader.readString(),
      diapers: _nonNegative(reader.readInt()),
      wipes: _nonNegative(reader.readInt()),
      milk: _nonNegative(reader.readInt()),
      milkUnit: reader.readByte() == CrecheMilkUnit.grams.index
          ? CrecheMilkUnit.grams
          : CrecheMilkUnit.cans,
      babyId: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, CrecheStock obj) {
    writer
      ..writeString(obj.id)
      ..writeInt(obj.diapers < 0 ? 0 : obj.diapers)
      ..writeInt(obj.wipes < 0 ? 0 : obj.wipes)
      ..writeInt(obj.milk < 0 ? 0 : obj.milk)
      ..writeByte(obj.milkUnit.index)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CrecheStockAdapter && typeId == other.typeId;
}

int _nonNegative(int value) => value < 0 ? 0 : value;

String crecheStockKey(String babyId) {
  return 'creche:${babyId.isEmpty ? 'local' : babyId}';
}
