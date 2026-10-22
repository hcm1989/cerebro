import 'package:hive/hive.dart';

const _unset = Object();

class SleepSession {
  const SleepSession({
    required this.id,
    required this.start,
    this.end,
    this.quality,
    this.notes = '',
    this.babyId = '',
  });

  final String id;
  final DateTime start;
  final DateTime? end;
  final int? quality;
  final String notes;
  final String babyId;

  bool get isInProgress => end == null;

  Duration get duration => (end ?? DateTime.now()).difference(start);

  SleepSession copyWith({
    String? id,
    DateTime? start,
    Object? end = _unset,
    int? quality,
    String? notes,
    String? babyId,
  }) {
    return SleepSession(
      id: id ?? this.id,
      start: start ?? this.start,
      end: identical(end, _unset) ? this.end : end as DateTime?,
      quality: quality ?? this.quality,
      notes: notes ?? this.notes,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SleepSession &&
            id == other.id &&
            start == other.start &&
            end == other.end &&
            quality == other.quality &&
            notes == other.notes &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(id, start, end, quality, notes, babyId);
}

class SleepSessionAdapter extends TypeAdapter<SleepSession> {
  @override
  final int typeId = 1;

  @override
  SleepSession read(BinaryReader reader) {
    return SleepSession(
      id: reader.readString(),
      start: reader.read() as DateTime,
      end: reader.read() as DateTime?,
      quality: reader.read() as int?,
      notes: reader.readString(),
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, SleepSession obj) {
    writer
      ..writeString(obj.id)
      ..write(obj.start)
      ..write(obj.end)
      ..write(obj.quality)
      ..writeString(obj.notes)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SleepSessionAdapter && typeId == other.typeId;
}
