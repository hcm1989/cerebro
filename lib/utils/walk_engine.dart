import '../models/mother_walk.dart';
import 'walk_geometry.dart';

/// Foreground walk session: pause skips distance, duration is active time only.
class WalkEngine {
  WalkEngine({DateTime? startedAt}) : startedAt = startedAt ?? DateTime.now();

  DateTime startedAt;
  Duration elapsed = Duration.zero;
  DateTime? runningSince;
  bool paused = true;
  double distanceMeters = 0;
  WalkPoint? lastAccepted;
  WalkPoint? lastStored;
  final List<WalkPoint> points = [];

  bool get isRunning => !paused && runningSince != null;

  double get distanceKm => distanceMeters / 1000;

  Duration elapsedAt(DateTime now) {
    var total = elapsed;
    final since = runningSince;
    if (since != null && now.isAfter(since)) {
      total += now.difference(since);
    }
    return total;
  }

  void start(DateTime now) {
    startedAt = now;
    elapsed = Duration.zero;
    runningSince = now;
    paused = false;
    distanceMeters = 0;
    lastAccepted = null;
    lastStored = null;
    points.clear();
  }

  void pause(DateTime now) {
    if (paused) return;
    elapsed = elapsedAt(now);
    runningSince = null;
    paused = true;
    lastAccepted = null;
  }

  void resume(DateTime now) {
    if (!paused) return;
    runningSince = now;
    paused = false;
    lastAccepted = null;
  }

  /// Adds [point] when running and the sample looks like a walk, not GPS noise.
  bool addPoint(WalkPoint point) {
    if (paused) return false;
    if (!WalkGeometry.isAccurate(point)) return false;
    final previous = lastAccepted;
    if (previous != null) {
      if (!WalkGeometry.isPlausibleSegment(previous, point)) return false;
      distanceMeters += WalkGeometry.haversineBetween(previous, point);
    }
    lastAccepted = point;
    if (WalkGeometry.shouldStore(lastStored: lastStored, candidate: point)) {
      points.add(point);
      lastStored = point;
    }
    return true;
  }

  List<WalkPoint> sampledPoints() {
    final sampled = List<WalkPoint>.from(points);
    final last = lastAccepted;
    if (last != null && (sampled.isEmpty || sampled.last != last)) {
      sampled.add(last);
    }
    return WalkGeometry.downsample(sampled);
  }

  MotherWalk toWalk({
    required String id,
    required DateTime endedAt,
    String notes = '',
  }) {
    var seconds = elapsedAt(endedAt).inSeconds;
    if (seconds < 0) seconds = 0;
    return MotherWalk(
      id: id,
      startedAt: startedAt,
      endedAt: endedAt,
      distanceKm: distanceKm,
      durationSeconds: seconds,
      source: WalkSource.gps,
      points: sampledPoints(),
      notes: notes,
    );
  }

  Map<String, dynamic> toJson({DateTime? now}) {
    final at = now ?? DateTime.now();
    return {
      'startedAt': startedAt.millisecondsSinceEpoch,
      'elapsedMs': elapsedAt(at).inMilliseconds,
      'runningSince': null,
      'paused': true,
      'distanceMeters': distanceMeters,
      'lastAccepted': lastAccepted?.toJson(),
      'lastStored': lastStored?.toJson(),
      'points': [for (final point in points) point.toJson()],
    };
  }

  static WalkEngine? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final startedAtMs = raw['startedAt'];
    if (startedAtMs is! num) return null;
    final engine = WalkEngine(
      startedAt: DateTime.fromMillisecondsSinceEpoch(startedAtMs.toInt()),
    );
    final elapsedMs = raw['elapsedMs'];
    engine.elapsed = Duration(
      milliseconds: elapsedMs is num ? elapsedMs.toInt() : 0,
    );
    engine.paused = true;
    engine.runningSince = null;
    final distance = raw['distanceMeters'];
    engine.distanceMeters = distance is num ? distance.toDouble() : 0;
    engine.lastAccepted = WalkPoint.fromJson(raw['lastAccepted']);
    engine.lastStored = WalkPoint.fromJson(raw['lastStored']);
    final pointsRaw = raw['points'];
    if (pointsRaw is List) {
      for (final item in pointsRaw) {
        final point = WalkPoint.fromJson(item);
        if (point != null) engine.points.add(point);
      }
    }
    return engine;
  }
}
