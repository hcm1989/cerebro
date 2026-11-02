import 'package:hive/hive.dart';

enum CrecheFeedKind { breast, bottle, solid }

/// Morning drop-off note for one baby on one local day.
/// Hive typeId 24, box `creche_intakes`.
class CrecheIntake {
  const CrecheIntake({
    required this.id,
    required this.day,
    required this.lastFeedAt,
    required this.lastFeedKind,
    this.nightSleep = '',
    this.medsAllergies = '',
    this.dayNotes = '',
    this.babyId = '',
  });

  final String id;
  final DateTime day;
  final DateTime lastFeedAt;
  final CrecheFeedKind lastFeedKind;
  final String nightSleep;
  final String medsAllergies;
  final String dayNotes;
  final String babyId;

  CrecheIntake copyWith({
    String? id,
    DateTime? day,
    DateTime? lastFeedAt,
    CrecheFeedKind? lastFeedKind,
    String? nightSleep,
    String? medsAllergies,
    String? dayNotes,
    String? babyId,
  }) {
    return CrecheIntake(
      id: id ?? this.id,
      day: day ?? this.day,
      lastFeedAt: lastFeedAt ?? this.lastFeedAt,
      lastFeedKind: lastFeedKind ?? this.lastFeedKind,
      nightSleep: nightSleep ?? this.nightSleep,
      medsAllergies: medsAllergies ?? this.medsAllergies,
      dayNotes: dayNotes ?? this.dayNotes,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CrecheIntake &&
            id == other.id &&
            day == other.day &&
            lastFeedAt == other.lastFeedAt &&
            lastFeedKind == other.lastFeedKind &&
            nightSleep == other.nightSleep &&
            medsAllergies == other.medsAllergies &&
            dayNotes == other.dayNotes &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    day,
    lastFeedAt,
    lastFeedKind,
    nightSleep,
    medsAllergies,
    dayNotes,
    babyId,
  );
}

class CrecheIntakeAdapter extends TypeAdapter<CrecheIntake> {
  @override
  final int typeId = 24;

  @override
  CrecheIntake read(BinaryReader reader) {
    return CrecheIntake(
      id: reader.readString(),
      day: reader.read() as DateTime,
      lastFeedAt: reader.read() as DateTime,
      lastFeedKind: _kind(reader.readByte()),
      nightSleep: reader.readString(),
      medsAllergies: reader.readString(),
      dayNotes: reader.readString(),
      babyId: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, CrecheIntake obj) {
    writer
      ..writeString(obj.id)
      ..write(obj.day)
      ..write(obj.lastFeedAt)
      ..writeByte(obj.lastFeedKind.index)
      ..writeString(obj.nightSleep)
      ..writeString(obj.medsAllergies)
      ..writeString(obj.dayNotes)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CrecheIntakeAdapter && typeId == other.typeId;
}

CrecheFeedKind _kind(int index) {
  if (index < 0 || index >= CrecheFeedKind.values.length) {
    return CrecheFeedKind.breast;
  }
  return CrecheFeedKind.values[index];
}

String crecheIntakeId(String babyId, DateTime day) {
  final local = day.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final date = local.day.toString().padLeft(2, '0');
  final baby = babyId.isEmpty ? 'local' : babyId;
  return 'intake:$baby:${local.year}$month$date';
}
