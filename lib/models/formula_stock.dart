import 'package:hive/hive.dart';

/// Formula powder stock ("lata de leite"). Hive typeId 21, box `formula_stock`.
///
/// One scoop of [scoopGrams] (default 4.4 g) makes [mlPerScoop] (default 30 ml).
/// Powder used for a bottle is `preparedMl * scoopGrams / mlPerScoop`.
class FormulaStock {
  const FormulaStock({
    required this.id,
    required this.closedCans,
    required this.openCanRemainingGrams,
    this.gramsPerCan = defaultGramsPerCan,
    this.scoopGrams = defaultScoopGrams,
    this.mlPerScoop = defaultMlPerScoop,
    required this.updatedAt,
    this.babyId = '',
  });

  static const defaultGramsPerCan = 800;
  static const defaultScoopGrams = 4.4;
  static const defaultMlPerScoop = 30;
  static const minGramsPerCan = 100;
  static const maxGramsPerCan = 5000;
  static const legacyDefaultMlPerCan = 5600;

  final String id;
  final int closedCans;
  final double openCanRemainingGrams;
  final int gramsPerCan;
  final double scoopGrams;
  final int mlPerScoop;
  final DateTime updatedAt;
  final String babyId;

  bool get hasStock => closedCans > 0 || openCanRemainingGrams >= 0.05;

  int get effectiveGramsPerCan =>
      gramsPerCan < minGramsPerCan ? defaultGramsPerCan : gramsPerCan;

  double get effectiveScoopGrams =>
      scoopGrams <= 0 ? defaultScoopGrams : scoopGrams;

  int get effectiveMlPerScoop =>
      mlPerScoop <= 0 ? defaultMlPerScoop : mlPerScoop;

  /// Prepared milk still in the open can, from the scoop rule.
  int get approxPreparedMl {
    final grams = openCanRemainingGrams;
    final scoop = effectiveScoopGrams;
    if (grams <= 0 || scoop <= 0) return 0;
    return (grams * effectiveMlPerScoop / scoop).round();
  }

  static int gramsMilli(double grams) {
    if (grams <= 0) return 0;
    return (grams * 1000).round();
  }

  static double roundGrams(double grams) {
    if (grams <= 0) return 0;
    return gramsMilli(grams) / 1000.0;
  }

  /// "320", "13.2", or "0".
  static String formatGramsAmount(double grams) {
    if (grams < 0.05) return '0';
    final tenths = (grams * 10).round();
    if (tenths <= 0) return '0';
    if (tenths % 10 == 0) return '${tenths ~/ 10}';
    return (tenths / 10).toStringAsFixed(1);
  }

  /// "0.8 kg" for 800 g. Other weights keep up to 3 decimals.
  static String formatCanKg(int grams) {
    if (grams <= 0) return '0.0 kg';
    if (grams % 100 == 0) {
      return '${(grams / 1000).toStringAsFixed(1)} kg';
    }
    var text = (grams / 1000).toStringAsFixed(3);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    return '$text kg';
  }

  /// Powder grams for [preparedMl] of mixed milk.
  double gramsForPreparedMl(int preparedMl) {
    return _preparedMilli(preparedMl) / 1000.0;
  }

  int _preparedMilli(int preparedMl) {
    if (preparedMl <= 0) return 0;
    final perScoop = effectiveMlPerScoop;
    if (perScoop <= 0) return 0;
    final scoopMilli = (effectiveScoopGrams * 1000).round();
    if (scoopMilli <= 0) return 0;
    final milli = ((preparedMl * scoopMilli) / perScoop).round();
    if (milli <= 0) return 0;
    return milli;
  }

  FormulaStock copyWith({
    String? id,
    int? closedCans,
    double? openCanRemainingGrams,
    int? gramsPerCan,
    double? scoopGrams,
    int? mlPerScoop,
    DateTime? updatedAt,
    String? babyId,
  }) {
    return FormulaStock(
      id: id ?? this.id,
      closedCans: closedCans ?? this.closedCans,
      openCanRemainingGrams:
          openCanRemainingGrams ?? this.openCanRemainingGrams,
      gramsPerCan: gramsPerCan ?? this.gramsPerCan,
      scoopGrams: scoopGrams ?? this.scoopGrams,
      mlPerScoop: mlPerScoop ?? this.mlPerScoop,
      updatedAt: updatedAt ?? this.updatedAt,
      babyId: babyId ?? this.babyId,
    );
  }

  /// Subtracts powder for [preparedMl], opening closed cans while short.
  FormulaConsumeResult consumePreparedMl(int preparedMl) {
    return _consumeMilli(_preparedMilli(preparedMl));
  }

  FormulaConsumeResult _consumeMilli(int milli) {
    if (milli <= 0) {
      return FormulaConsumeResult(stock: this, insufficient: false);
    }
    var remaining = gramsMilli(openCanRemainingGrams) - milli;
    var closed = closedCans;
    final perCan = effectiveGramsPerCan * 1000;
    while (remaining < 0 && closed > 0 && perCan > 0) {
      closed -= 1;
      remaining += perCan;
    }
    var insufficient = false;
    if (remaining < 0) {
      remaining = 0;
      insufficient = true;
    }
    return FormulaConsumeResult(
      stock: copyWith(
        closedCans: closed,
        openCanRemainingGrams: remaining / 1000.0,
      ),
      insufficient: insufficient,
    );
  }

  /// Puts the powder for [preparedMl] back. A full can becomes a closed can.
  FormulaStock restorePreparedMl(int preparedMl) {
    final milli = _preparedMilli(preparedMl);
    if (milli <= 0) return this;
    var remaining = gramsMilli(openCanRemainingGrams) + milli;
    var closed = closedCans;
    final perCan = effectiveGramsPerCan * 1000;
    while (perCan > 0 && remaining >= perCan) {
      remaining -= perCan;
      closed += 1;
    }
    if (remaining < 0) remaining = 0;
    return copyWith(
      closedCans: closed,
      openCanRemainingGrams: remaining / 1000.0,
    );
  }

  /// Reads a v1 record stored as prepared millilitres per can.
  static FormulaStock fromLegacyMl({
    required String id,
    required int closedCans,
    required int remainingMl,
    required int mlPerCan,
    required DateTime updatedAt,
    String babyId = '',
  }) {
    final perCan = _gramsPerCanFromLegacy(mlPerCan);
    var remaining = 0.0;
    if (remainingMl > 0) {
      remaining = FormulaStock(
        id: id,
        closedCans: 0,
        openCanRemainingGrams: 0,
        updatedAt: updatedAt,
      ).gramsForPreparedMl(remainingMl);
      if (remaining > perCan) remaining = perCan.toDouble();
    }
    return FormulaStock(
      id: id,
      closedCans: closedCans < 0 ? 0 : closedCans,
      openCanRemainingGrams: remaining,
      gramsPerCan: perCan,
      updatedAt: updatedAt,
      babyId: babyId,
    );
  }

  static int _gramsPerCanFromLegacy(int mlPerCan) {
    if (mlPerCan <= 0 || mlPerCan == legacyDefaultMlPerCan) {
      return defaultGramsPerCan;
    }
    final grams = FormulaStock(
      id: '',
      closedCans: 0,
      openCanRemainingGrams: 0,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
    ).gramsForPreparedMl(mlPerCan).round();
    if (grams < minGramsPerCan) return defaultGramsPerCan;
    return grams;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FormulaStock &&
            id == other.id &&
            closedCans == other.closedCans &&
            gramsMilli(openCanRemainingGrams) ==
                gramsMilli(other.openCanRemainingGrams) &&
            gramsPerCan == other.gramsPerCan &&
            gramsMilli(scoopGrams) == gramsMilli(other.scoopGrams) &&
            mlPerScoop == other.mlPerScoop &&
            updatedAt == other.updatedAt &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    closedCans,
    gramsMilli(openCanRemainingGrams),
    gramsPerCan,
    gramsMilli(scoopGrams),
    mlPerScoop,
    updatedAt,
    babyId,
  );
}

class FormulaConsumeResult {
  const FormulaConsumeResult({required this.stock, required this.insufficient});

  final FormulaStock stock;
  final bool insufficient;
}

class FormulaStockAdapter extends TypeAdapter<FormulaStock> {
  @override
  final int typeId = 21;

  @override
  FormulaStock read(BinaryReader reader) {
    final id = reader.readString();
    var closedCans = reader.readInt();
    final legacyRemainingMl = reader.readInt();
    final legacyMlPerCan = reader.readInt();
    final updatedAt = reader.read() as DateTime;
    final babyId = reader.availableBytes > 0 ? reader.readString() : '';
    if (closedCans < 0) closedCans = 0;

    // v2 appends a version byte and powder fields after babyId.
    if (reader.availableBytes > 0) {
      final version = reader.readByte();
      if (version >= 2 && reader.availableBytes >= 24) {
        var remaining = reader.readDouble();
        var gramsPerCan = reader.readInt();
        var scoop = reader.readDouble();
        var mlPerScoop = reader.readInt();
        if (remaining < 0) remaining = 0;
        if (gramsPerCan < FormulaStock.minGramsPerCan) {
          gramsPerCan = FormulaStock.defaultGramsPerCan;
        }
        if (scoop <= 0) scoop = FormulaStock.defaultScoopGrams;
        if (mlPerScoop <= 0) mlPerScoop = FormulaStock.defaultMlPerScoop;
        if (remaining > gramsPerCan) remaining = gramsPerCan.toDouble();
        return FormulaStock(
          id: id,
          closedCans: closedCans,
          openCanRemainingGrams: FormulaStock.roundGrams(remaining),
          gramsPerCan: gramsPerCan,
          scoopGrams: scoop,
          mlPerScoop: mlPerScoop,
          updatedAt: updatedAt,
          babyId: babyId,
        );
      }
    }

    return FormulaStock.fromLegacyMl(
      id: id,
      closedCans: closedCans,
      remainingMl: legacyRemainingMl < 0 ? 0 : legacyRemainingMl,
      mlPerCan: legacyMlPerCan,
      updatedAt: updatedAt,
      babyId: babyId,
    );
  }

  @override
  void write(BinaryWriter writer, FormulaStock obj) {
    var closed = obj.closedCans;
    if (closed < 0) closed = 0;
    var gramsPerCan = obj.gramsPerCan;
    if (gramsPerCan < FormulaStock.minGramsPerCan) {
      gramsPerCan = FormulaStock.defaultGramsPerCan;
    }
    var scoop = obj.scoopGrams;
    if (scoop <= 0) scoop = FormulaStock.defaultScoopGrams;
    var mlPerScoop = obj.mlPerScoop;
    if (mlPerScoop <= 0) mlPerScoop = FormulaStock.defaultMlPerScoop;
    var remaining = obj.openCanRemainingGrams;
    if (remaining < 0) remaining = 0;
    if (remaining > gramsPerCan) remaining = gramsPerCan.toDouble();
    remaining = FormulaStock.roundGrams(remaining);
    writer
      ..writeString(obj.id)
      ..writeInt(closed)
      ..writeInt(0)
      ..writeInt(0)
      ..write(obj.updatedAt)
      ..writeString(obj.babyId)
      ..writeByte(2)
      ..writeDouble(remaining)
      ..writeInt(gramsPerCan)
      ..writeDouble(scoop)
      ..writeInt(mlPerScoop);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FormulaStockAdapter && typeId == other.typeId;
}
