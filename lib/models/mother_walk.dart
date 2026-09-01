import 'package:hive/hive.dart';

const _unset = Object();

enum WalkSource { manual, gps }

class WalkPoint {
  const WalkPoint({
    required this.latitude,
    required this.longitude,
    required this.at,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final DateTime at;
  final double? accuracyMeters;

  Map<String, dynamic> toJson() {
    return {
      'lat': latitude,
      'lng': longitude,
      'at': at.millisecondsSinceEpoch,
      'acc': accuracyMeters,
    };
  }

  static WalkPoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final lat = raw['lat'];
    final lng = raw['lng'];
    final at = raw['at'];
    if (lat is! num || lng is! num || at is! num) return null;
    final acc = raw['acc'];
    return WalkPoint(
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
      accuracyMeters: acc is num ? acc.toDouble() : null,
    );
  }

  List<dynamic> toHiveRow() {
    return [latitude, longitude, at.millisecondsSinceEpoch, accuracyMeters];
  }

  static List<WalkPoint> decodeList(dynamic raw) {
    if (raw is! List) return const [];
    final points = <WalkPoint>[];
    for (final item in raw) {
      if (item is Map) {
        final parsed = WalkPoint.fromJson(item);
        if (parsed != null) points.add(parsed);
        continue;
      }
      if (item is! List || item.length < 3) continue;
      final lat = item[0];
      final lng = item[1];
      final at = item[2];
      if (lat is! num || lng is! num || at is! num) continue;
      final acc = item.length > 3 ? item[3] : null;
      points.add(
        WalkPoint(
          latitude: lat.toDouble(),
          longitude: lng.toDouble(),
          at: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
          accuracyMeters: acc is num ? acc.toDouble() : null,
        ),
      );
    }
    return points;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WalkPoint &&
            latitude == other.latitude &&
            longitude == other.longitude &&
            at == other.at &&
            accuracyMeters == other.accuracyMeters;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude, at, accuracyMeters);
}

class MotherWalk {
  const MotherWalk({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.distanceKm,
    required this.durationSeconds,
    required this.source,
    this.points = const [],
    this.notes = '',
  });

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceKm;
  final int durationSeconds;
  final WalkSource source;
  final List<WalkPoint> points;
  final String notes;

  Duration get duration => Duration(seconds: durationSeconds);

  MotherWalk copyWith({
    String? id,
    DateTime? startedAt,
    DateTime? endedAt,
    double? distanceKm,
    int? durationSeconds,
    WalkSource? source,
    List<WalkPoint>? points,
    Object? notes = _unset,
  }) {
    return MotherWalk(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceKm: distanceKm ?? this.distanceKm,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      source: source ?? this.source,
      points: points ?? this.points,
      notes: identical(notes, _unset) ? this.notes : notes as String,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MotherWalk &&
            id == other.id &&
            startedAt == other.startedAt &&
            endedAt == other.endedAt &&
            distanceKm == other.distanceKm &&
            durationSeconds == other.durationSeconds &&
            source == other.source &&
            notes == other.notes &&
            _samePoints(points, other.points);
  }

  @override
  int get hashCode => Object.hash(
        id,
        startedAt,
        endedAt,
        distanceKm,
        durationSeconds,
        source,
        notes,
        Object.hashAll(points),
      );
}

bool _samePoints(List<WalkPoint> a, List<WalkPoint> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class MotherWalkAdapter extends TypeAdapter<MotherWalk> {
  @override
  final int typeId = 15;

  @override
  MotherWalk read(BinaryReader reader) {
    return MotherWalk(
      id: reader.readString(),
      startedAt: reader.read() as DateTime,
      endedAt: reader.read() as DateTime,
      distanceKm: reader.readDouble(),
      durationSeconds: reader.readInt(),
      source: WalkSource.values[reader.readByte()],
      points: WalkPoint.decodeList(reader.read()),
      notes: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, MotherWalk obj) {
    writer
      ..writeString(obj.id)
      ..write(obj.startedAt)
      ..write(obj.endedAt)
      ..writeDouble(obj.distanceKm)
      ..writeInt(obj.durationSeconds)
      ..writeByte(obj.source.index)
      ..write([for (final point in obj.points) point.toHiveRow()])
      ..writeString(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotherWalkAdapter && typeId == other.typeId;
}
