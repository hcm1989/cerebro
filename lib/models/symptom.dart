import 'package:hive/hive.dart';

const _unset = Object();

enum SymptomKind { fever, colic, other }

class Symptom {
  const Symptom({
    required this.id,
    required this.kind,
    this.temperatureC,
    this.notes = '',
    required this.at,
    this.babyId = '',
  });

  final String id;
  final SymptomKind kind;
  final double? temperatureC;
  final String notes;
  final DateTime at;
  final String babyId;

  Symptom copyWith({
    String? id,
    SymptomKind? kind,
    Object? temperatureC = _unset,
    String? notes,
    DateTime? at,
    String? babyId,
  }) {
    return Symptom(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      temperatureC: identical(temperatureC, _unset)
          ? this.temperatureC
          : temperatureC as double?,
      notes: notes ?? this.notes,
      at: at ?? this.at,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Symptom &&
            id == other.id &&
            kind == other.kind &&
            temperatureC == other.temperatureC &&
            notes == other.notes &&
            at == other.at &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, kind, temperatureC, notes, at, babyId);
}

class SymptomAdapter extends TypeAdapter<Symptom> {
  @override
  final int typeId = 6;

  @override
  Symptom read(BinaryReader reader) {
    return Symptom(
      id: reader.readString(),
      kind: SymptomKind.values[reader.readByte()],
      temperatureC: reader.read() as double?,
      notes: reader.readString(),
      at: reader.read() as DateTime,
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, Symptom obj) {
    writer
      ..writeString(obj.id)
      ..writeByte(obj.kind.index)
      ..write(obj.temperatureC)
      ..writeString(obj.notes)
      ..write(obj.at)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SymptomAdapter && typeId == other.typeId;
}
