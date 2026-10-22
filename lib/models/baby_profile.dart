import 'package:hive/hive.dart';

enum BabySex { unspecified, male, female }

/// Baby profile. [birthDate] is required to persist a profile.
class BabyProfile {
  const BabyProfile({
    required this.id,
    this.name = '',
    required this.birthDate,
    this.sex = BabySex.unspecified,
    this.dueDate,
    this.gestationalWeeks,
    this.photoPath,
    this.familyId,
  });

  final String id;
  final String name;
  final DateTime birthDate;
  final BabySex sex;
  final DateTime? dueDate;
  final int? gestationalWeeks;
  final String? photoPath;
  final String? familyId;

  BabyProfile copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    BabySex? sex,
    Object? dueDate = _unset,
    Object? gestationalWeeks = _unset,
    Object? photoPath = _unset,
    Object? familyId = _unset,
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
      photoPath: identical(photoPath, _unset)
          ? this.photoPath
          : photoPath as String?,
      familyId: identical(familyId, _unset) ? this.familyId : familyId as String?,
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
            gestationalWeeks == other.gestationalWeeks &&
            photoPath == other.photoPath &&
            familyId == other.familyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    birthDate,
    sex,
    dueDate,
    gestationalWeeks,
    photoPath,
    familyId,
  );
}

const _unset = Object();

class BabyProfileAdapter extends TypeAdapter<BabyProfile> {
  @override
  final int typeId = 8;

  @override
  BabyProfile read(BinaryReader reader) {
    final id = reader.readString();
    final name = reader.readString();
    final birthDate = reader.read() as DateTime;
    final sex = BabySex.values[reader.readByte()];
    final dueDate = reader.read() as DateTime?;
    final gestationalWeeks = reader.read() as int?;
    String? photoPath;
    String? familyId;
    if (reader.availableBytes > 0) {
      final raw = reader.read() as String?;
      photoPath = raw == null || raw.isEmpty ? null : raw;
    }
    if (reader.availableBytes > 0) {
      final raw = reader.read() as String?;
      familyId = raw == null || raw.isEmpty ? null : raw;
    }
    return BabyProfile(
      id: id,
      name: name,
      birthDate: birthDate,
      sex: sex,
      dueDate: dueDate,
      gestationalWeeks: gestationalWeeks,
      photoPath: photoPath,
      familyId: familyId,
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
      ..write(obj.gestationalWeeks)
      ..write(obj.photoPath)
      ..write(obj.familyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BabyProfileAdapter && typeId == other.typeId;
}
