import 'package:hive/hive.dart';

const _unset = Object();

enum MilestoneCategory { motor, social, language, other }

class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.at,
    this.notes = '',
    this.photoPath,
    required this.category,
  });

  final String id;
  final String title;
  final DateTime at;
  final String notes;
  final String? photoPath;
  final MilestoneCategory category;

  Milestone copyWith({
    String? id,
    String? title,
    DateTime? at,
    String? notes,
    Object? photoPath = _unset,
    MilestoneCategory? category,
  }) {
    return Milestone(
      id: id ?? this.id,
      title: title ?? this.title,
      at: at ?? this.at,
      notes: notes ?? this.notes,
      photoPath: identical(photoPath, _unset)
          ? this.photoPath
          : photoPath as String?,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Milestone &&
            id == other.id &&
            title == other.title &&
            at == other.at &&
            notes == other.notes &&
            photoPath == other.photoPath &&
            category == other.category;
  }

  @override
  int get hashCode => Object.hash(id, title, at, notes, photoPath, category);
}

class MilestoneAdapter extends TypeAdapter<Milestone> {
  @override
  final int typeId = 9;

  @override
  Milestone read(BinaryReader reader) {
    return Milestone(
      id: reader.readString(),
      title: reader.readString(),
      at: reader.read() as DateTime,
      notes: reader.readString(),
      photoPath: reader.read() as String?,
      category: MilestoneCategory.values[reader.readByte()],
    );
  }

  @override
  void write(BinaryWriter writer, Milestone obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..write(obj.at)
      ..writeString(obj.notes)
      ..write(obj.photoPath)
      ..writeByte(obj.category.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MilestoneAdapter && typeId == other.typeId;
}
