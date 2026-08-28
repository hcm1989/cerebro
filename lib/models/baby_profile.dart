import 'package:hive/hive.dart';

enum BabySex { unspecified, male, female }

/// Local-only baby profile. [birthDate] is required to persist a profile.
class BabyProfile {
  const BabyProfile({
    required this.id,
    this.name = '',
    required this.birthDate,
    this.sex = BabySex.unspecified,
    this.dueDate,
    this.gestationalWeeks,
  });

  final String id;
  final String name;
  final DateTime birthDate;
  final BabySex sex;
  final DateTime? dueDate;
  final int? gestationalWeeks;

  BabyProfile copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    BabySex? sex,
    Object? dueDate = _unset,
    Object? gestationalWeeks = _unset,
  }) {
    return BabyProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      sex: sex ?? this.sex,
      dueDate: identical(dueDate, _unset) ? this.dueDate : dueDate as DateTime?,
      gestationalWeeks: identical(gestationalWeeks, _unset)
          ? this.gestationalWeeks
          : gestationalWeeks as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BabyProfile &&
            id == other.id &&
            name == other.name &&
            birthDate == other.birthDate &&
            sex == other.sex &&
            dueDate == other.dueDate &&
            gestationalWeeks == other.gestationalWeeks;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    birthDate,
    sex,
    dueDate,
    gestationalWeeks,
  );
}

const _unset = Object();

class BabyProfileAdapter extends TypeAdapter<BabyProfile> {
  @override
  final int typeId = 8;

  @override
  BabyProfile read(BinaryReader reader) {
    return BabyProfile(
      id: reader.readString(),
      name: reader.readString(),
      birthDate: reader.read() as DateTime,
      sex: BabySex.values[reader.readByte()],
      dueDate: reader.read() as DateTime?,
      gestationalWeeks: reader.read() as int?,
    );
  }

  @override
  void write(BinaryWriter writer, BabyProfile obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..write(obj.birthDate)
      ..writeByte(obj.sex.index)
      ..write(obj.dueDate)
      ..write(obj.gestationalWeeks);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BabyProfileAdapter && typeId == other.typeId;
}
