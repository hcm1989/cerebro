import 'package:hive/hive.dart';

enum CrecheMood { well, irritable, sleepy }

/// Marks an existing care record as logged at daycare.
/// Hive typeId 23, box `care_origins`. The row id is not the event id.
class CareOrigin {
  const CareOrigin({
    required this.id,
    required this.recordId,
    this.mood,
    this.activity = '',
    this.babyId = '',
  });

  final String id;
  final String recordId;
  final CrecheMood? mood;
  final String activity;
  final String babyId;

  CareOrigin copyWith({
    String? id,
    String? recordId,
    CrecheMood? mood,
    bool clearMood = false,
    String? activity,
    String? babyId,
  }) {
    return CareOrigin(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      mood: clearMood ? null : (mood ?? this.mood),
      activity: activity ?? this.activity,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CareOrigin &&
            id == other.id &&
            recordId == other.recordId &&
            mood == other.mood &&
            activity == other.activity &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, recordId, mood, activity, babyId);
}

class CareOriginAdapter extends TypeAdapter<CareOrigin> {
  @override
  final int typeId = 23;

  @override
  CareOrigin read(BinaryReader reader) {
    final moodByte = reader.readByte();
    return CareOrigin(
      id: reader.readString(),
      recordId: reader.readString(),
      mood: moodByte >= CrecheMood.values.length ? null : CrecheMood.values[moodByte],
      activity: reader.readString(),
      babyId: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, CareOrigin obj) {
    writer
      ..writeByte(obj.mood?.index ?? 255)
      ..writeString(obj.id)
      ..writeString(obj.recordId)
      ..writeString(obj.activity)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CareOriginAdapter && typeId == other.typeId;
}
