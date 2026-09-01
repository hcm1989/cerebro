import 'dart:math' as math;

import '../models/mother_walk.dart';

/// Distance and GPS-quality rules for mother walks.
class WalkGeometry {
  WalkGeometry._();

  static const earthRadiusMeters = 6371000.0;
  static const maxAccuracyMeters = 40.0;
  static const maxSpeedMps = 8.0;
  static const minSegmentMeters = 3.0;
  static const sampleMinMeters = 15.0;
  static const sampleMinSeconds = 10;
  static const maxStoredPoints = 800;

  static double toRadians(double degrees) => degrees * math.pi / 180;

  static double haversineMeters({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    final dLat = toRadians(toLat - fromLat);
    final dLng = toRadians(toLng - fromLng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(toRadians(fromLat)) *
            math.cos(toRadians(toLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double haversineBetween(WalkPoint a, WalkPoint b) {
    return haversineMeters(
      fromLat: a.latitude,
      fromLng: a.longitude,
      toLat: b.latitude,
      toLng: b.longitude,
    );
  }

  static bool isAccurate(WalkPoint point) {
    final accuracy = point.accuracyMeters;
    if (accuracy == null) return true;
    return accuracy <= maxAccuracyMeters;
  }

  /// Whether [next] should add distance after [previous].
  static bool isPlausibleSegment(WalkPoint previous, WalkPoint next) {
    final meters = haversineBetween(previous, next);
    if (meters < minSegmentMeters) return false;
    final seconds = next.at.difference(previous.at).inMilliseconds / 1000.0;
    if (seconds <= 0) return false;
    return meters / seconds <= maxSpeedMps;
  }

  static bool shouldStore({
    required WalkPoint? lastStored,
    required WalkPoint candidate,
  }) {
    if (lastStored == null) return true;
    final meters = haversineBetween(lastStored, candidate);
    if (meters >= sampleMinMeters) return true;
    final seconds = candidate.at.difference(lastStored.at).inSeconds;
    return seconds >= sampleMinSeconds && meters >= minSegmentMeters;
  }

  static List<WalkPoint> downsample(List<WalkPoint> points) {
    if (points.length <= maxStoredPoints) return List<WalkPoint>.from(points);
    if (maxStoredPoints < 2) return [points.last];
    final kept = <WalkPoint>[points.first];
    final inner = maxStoredPoints - 2;
    for (var i = 1; i <= inner; i++) {
      final index = ((points.length - 1) * i / (inner + 1)).round();
      final point = points[index];
      if (point != kept.last) kept.add(point);
    }
    if (kept.last != points.last) kept.add(points.last);
    return kept;
  }
}
