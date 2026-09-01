import 'package:hive/hive.dart';

/// Per-record sync metadata. Not stored on model adapters (typeIds 0–16).
class SyncMeta {
  const SyncMeta({
    required this.id,
    required this.collection,
    required this.updatedAt,
    required this.createdById,
    required this.createdByName,
    this.deleted = false,
    this.dirty = false,
  });

  /// Same as the Hive record id.
  final String id;
  final String collection;
  final DateTime updatedAt;
  final String createdById;
  final String createdByName;
  final bool deleted;
  final bool dirty;

  SyncMeta copyWith({
    String? id,
    String? collection,
    DateTime? updatedAt,
    String? createdById,
    String? createdByName,
    bool? deleted,
    bool? dirty,
  }) {
    return SyncMeta(
      id: id ?? this.id,
      collection: collection ?? this.collection,
      updatedAt: updatedAt ?? this.updatedAt,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
      deleted: deleted ?? this.deleted,
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SyncMeta &&
            id == other.id &&
            collection == other.collection &&
            updatedAt == other.updatedAt &&
            createdById == other.createdById &&
            createdByName == other.createdByName &&
            deleted == other.deleted &&
            dirty == other.dirty;
  }

  @override
  int get hashCode => Object.hash(
        id,
        collection,
        updatedAt,
        createdById,
        createdByName,
        deleted,
        dirty,
      );
}

class SyncMetaAdapter extends TypeAdapter<SyncMeta> {
  @override
  final int typeId = 17;

  @override
  SyncMeta read(BinaryReader reader) {
    return SyncMeta(
      id: reader.readString(),
      collection: reader.readString(),
      updatedAt: reader.read() as DateTime,
      createdById: reader.readString(),
      createdByName: reader.readString(),
      deleted: reader.readBool(),
      dirty: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, SyncMeta obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.collection)
      ..write(obj.updatedAt)
      ..writeString(obj.createdById)
      ..writeString(obj.createdByName)
      ..writeBool(obj.deleted)
      ..writeBool(obj.dirty);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncMetaAdapter && typeId == other.typeId;
}
