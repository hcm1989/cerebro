import 'package:hive/hive.dart';

enum SleepCueKind { yawn, eyeRub, stare, fuss, arch, lateCry }

enum SleepCueFollowedBy { sleep, feeding, nothing }

/// Optional baby sleep-cue log. Not medical advice. Hive typeId 20, box `sleep_cues`.
class SleepCue {
  const SleepCue({
    required this.id,
    required this.dateTime,
    required this.cues,
    required this.followedBy,
    this.notes = '',
    this.babyId = '',
  });

  final String id;
  final DateTime dateTime;
  final List<SleepCueKind> cues;
  final SleepCueFollowedBy followedBy;
  final String notes;
  final String babyId;

  static List<SleepCueKind> normalizeCues(Iterable<SleepCueKind> cues) {
    final unique = cues.toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return unique;
  }

  SleepCue copyWith({
    String? id,
    DateTime? dateTime,
    List<SleepCueKind>? cues,
    SleepCueFollowedBy? followedBy,
    String? notes,
    String? babyId,
  }) {
    return SleepCue(
      id: id ?? this.id,
      dateTime: dateTime ?? this.dateTime,
      cues: cues != null ? normalizeCues(cues) : this.cues,
      followedBy: followedBy ?? this.followedBy,
      notes: notes ?? this.notes,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SleepCue &&
            id == other.id &&
            dateTime == other.dateTime &&
            followedBy == other.followedBy &&
            notes == other.notes &&
            babyId == other.babyId &&
            _sameCues(cues, other.cues);
  }

  @override
  int get hashCode => Object.hash(
        id,
        dateTime,
        followedBy,
        notes,
        babyId,
        Object.hashAll(cues),
      );
}

bool _sameCues(List<SleepCueKind> a, List<SleepCueKind> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class SleepCueAdapter extends TypeAdapter<SleepCue> {
  @override
  final int typeId = 20;

  @override
  SleepCue read(BinaryReader reader) {
    final id = reader.readString();
    final dateTime = reader.read() as DateTime;
    final count = reader.readByte();
    final cues = <SleepCueKind>[];
    for (var i = 0; i < count; i++) {
      final index = reader.readByte();
      if (index >= 0 && index < SleepCueKind.values.length) {
        cues.add(SleepCueKind.values[index]);
      }
    }
    final followedIndex = reader.readByte();
    final followedBy = followedIndex >= 0 &&
            followedIndex < SleepCueFollowedBy.values.length
        ? SleepCueFollowedBy.values[followedIndex]
        : SleepCueFollowedBy.nothing;
    final notes = reader.readString();
    return SleepCue(
      id: id,
      dateTime: dateTime,
      cues: SleepCue.normalizeCues(cues),
      followedBy: followedBy,
      notes: notes,
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, SleepCue obj) {
    final cues = SleepCue.normalizeCues(obj.cues);
    writer
      ..writeString(obj.id)
      ..write(obj.dateTime)
      ..writeByte(cues.length);
    for (final cue in cues) {
      writer.writeByte(cue.index);
    }
    writer
      ..writeByte(obj.followedBy.index)
      ..writeString(obj.notes)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SleepCueAdapter && typeId == other.typeId;
}
