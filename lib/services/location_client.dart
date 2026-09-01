import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/mother_walk.dart';

enum LocationAccess { granted, denied, deniedForever, serviceDisabled, unavailable }

abstract class LocationClient {
  Future<LocationAccess> requestAccess();

  Stream<WalkPoint> watchPositions();
}

class GeolocatorLocationClient implements LocationClient {
  const GeolocatorLocationClient();

  @override
  Future<LocationAccess> requestAccess() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return LocationAccess.serviceDisabled;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse =>
          LocationAccess.granted,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.denied => LocationAccess.denied,
        _ => LocationAccess.unavailable,
      };
    } catch (_) {
      return LocationAccess.unavailable;
    }
  }

  @override
  Stream<WalkPoint> watchPositions() {
    return Geolocator.getPositionStream(
      locationSettings: _settings(),
    ).map((position) {
      return WalkPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        at: position.timestamp.toLocal(),
        accuracyMeters: position.accuracy,
      );
    });
  }

  LocationSettings _settings() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
          intervalDuration: const Duration(seconds: 2),
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return AppleSettings(
          accuracy: LocationAccuracy.best,
          activityType: ActivityType.fitness,
          distanceFilter: 5,
          pauseLocationUpdatesAutomatically: false,
          allowBackgroundLocationUpdates: false,
          showBackgroundLocationIndicator: false,
        );
      default:
        return const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 5,
        );
    }
  }
}
