import 'package:hive/hive.dart';

const _unset = Object();

enum MotherSleepQuality { bad, ok, good }

/// If [endAt] is earlier than [startAt], treat it as the next local day.
DateTime resolveMotherSleepEnd(DateTime startAt, DateTime endAt) {
  if (!endAt.isBefore(startAt)) return endAt;
  var resolved = endAt.add(const Duration(days: 1));
  while (!resolved.isAfter(startAt)) {
    resolved = resolved.add(const Duration(days: 1));
  }
  return resolved;
}

class MotherSleep {
  const MotherSleep({
    required this.id,
    required this.startAt,
    this.endAt,
    this.quality,
    this.notes = '',
  });

  final String id;
  final DateTime startAt;
  final DateTime? endAt;
  final MotherSleepQuality? quality;
  final String notes;

  bool get isInProgress => endAt == null;

  DateTime get effectiveEnd {
    final end = endAt;
    if (end == null) return DateTime.now();
    return resolveMotherSleepEnd(startAt, end);
  }

  Duration get duration => effectiveEnd.difference(startAt);

  MotherSleep copyWith({
    String? id,
    DateTime? startAt,
    Object? endAt = _unset,
    Object? quality = _unset,
    String? notes,
  }) {
    return MotherSleep(
      id: id ?? this.id,
      startAt: startAt ?? this.startAt,
      endAt: identical(endAt, _unset) ? this.endAt : endAt as DateTime?,
      quality: identical(quality, _unset)
          ? this.quality
          : quality as MotherSleepQuality?,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MotherSleep &&
            id == other.id &&
            startAt == other.startAt &&
            endAt == other.endAt &&
            quality == other.quality &&
            notes == other.notes;
  }

  @override
  int get hashCode => Object.hash(id, startAt, endAt, quality, notes);
}

class MotherSleepAdapter extends TypeAdapter<MotherSleep> {
  @override
  final int typeId = 16;

  @override
  MotherSleep read(BinaryReader reader) {
    return MotherSleep(
      id: reader.readString(),
      startAt: reader.read() as DateTime,
      endAt: reader.read() as DateTime?,
      quality: _qualityFrom(reader.read()),
      notes: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, MotherSleep obj) {
    writer
      ..writeString(obj.id)
      ..write(obj.startAt)
      ..write(obj.endAt)
      ..write(obj.quality?.index)
      ..writeString(obj.notes);
  }

  MotherSleepQuality? _qualityFrom(dynamic raw) {
    if (raw is! int) return null;
    if (raw < 0 || raw >= MotherSleepQuality.values.length) return null;
    return MotherSleepQuality.values[raw];
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotherSleepAdapter && typeId == other.typeId;
}
