import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cerebro/models/mother_walk.dart';
import 'package:cerebro/models/mother_water.dart';
import 'package:cerebro/models/timeline_entry.dart';
import 'package:cerebro/providers/hive_providers.dart';
import 'package:cerebro/providers/mother_walk_provider.dart';
import 'package:cerebro/providers/mother_water_provider.dart';
import 'package:cerebro/providers/walk_tracker_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/services/location_client.dart';
import 'package:cerebro/utils/walk_engine.dart';
import 'package:cerebro/utils/walk_geometry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

class FakeLocationClient implements LocationClient {
  FakeLocationClient({this.access = LocationAccess.granted});

  LocationAccess access;
  final controller = StreamController<WalkPoint>.broadcast();

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Stream<WalkPoint> watchPositions() => controller.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late ProviderContainer container;
  late FakeLocationClient location;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_walk_');
    await HiveService.initForTest(tempDir.path);
    location = FakeLocationClient();
    container = ProviderContainer(
      overrides: [
        locationClientProvider.overrideWithValue(location),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await location.controller.close();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  WalkPoint point({
    required double lat,
    required double lng,
    required DateTime at,
    double accuracy = 8,
  }) {
    return WalkPoint(
      latitude: lat,
      longitude: lng,
      at: at,
      accuracyMeters: accuracy,
    );
  }

  test('MotherWalk adapter typeId is 15; MotherWater stays 14', () {
    expect(MotherWalkAdapter().typeId, 15);
    expect(MotherWaterAdapter().typeId, 14);
  });

  test('haversine is the sum of accepted segments in km', () {
    const lisbonLat = 38.7223;
    const lisbonLng = -9.1393;
    const northLat = 38.7313;
    final meters = WalkGeometry.haversineMeters(
      fromLat: lisbonLat,
      fromLng: lisbonLng,
      toLat: northLat,
      toLng: lisbonLng,
    );
    expect(meters, closeTo(1000, 30));
  });

  test('engine ignores inaccurate points and jumps', () {
    final t0 = DateTime(2026, 8, 30, 10);
    final engine = WalkEngine();
    engine.start(t0);
    engine.addPoint(
      point(lat: 38.7223, lng: -9.1393, at: t0),
    );
    engine.addPoint(
      point(lat: 38.7224, lng: -9.1393, at: t0.add(const Duration(seconds: 4)), accuracy: 80),
    );
    engine.addPoint(
      point(lat: 39.0, lng: -9.1393, at: t0.add(const Duration(seconds: 5))),
    );
    expect(engine.distanceKm, 0);
    engine.addPoint(
      point(lat: 38.7313, lng: -9.1393, at: t0.add(const Duration(minutes: 12))),
    );
    expect(engine.distanceMeters, closeTo(1000, 30));
  });

  test('pause does not add distance; resume does not jump', () {
    final t0 = DateTime(2026, 8, 30, 11);
    final engine = WalkEngine();
    engine.start(t0);
    engine.addPoint(point(lat: 38.7223, lng: -9.1393, at: t0));
    engine.addPoint(
      point(lat: 38.7268, lng: -9.1393, at: t0.add(const Duration(minutes: 6))),
    );
    final beforePause = engine.distanceMeters;
    expect(beforePause, greaterThan(400));
    engine.pause(t0.add(const Duration(minutes: 6)));
    engine.addPoint(
      point(lat: 39.2, lng: -8.0, at: t0.add(const Duration(minutes: 20))),
    );
    expect(engine.distanceMeters, beforePause);
    final resumeAt = t0.add(const Duration(minutes: 21));
    engine.resume(resumeAt);
    engine.addPoint(point(lat: 38.7268, lng: -9.1393, at: resumeAt));
    engine.addPoint(
      point(
        lat: 38.7313,
        lng: -9.1393,
        at: resumeAt.add(const Duration(minutes: 6)),
      ),
    );
    expect(engine.distanceMeters, closeTo(beforePause + 500, 80));
    expect(
      engine.elapsedAt(resumeAt.add(const Duration(minutes: 6))),
      const Duration(minutes: 12),
    );
  });

  test('manual MotherWalk persists and stays source=manual', () {
    final started = DateTime(2026, 8, 30, 8);
    final ended = started.add(const Duration(minutes: 40));
    final notifier = container.read(motherWalkListProvider.notifier);
    notifier.add(
      MotherWalk(
        id: 'walk-manual',
        startedAt: started,
        endedAt: ended,
        distanceKm: 3.2,
        durationSeconds: 40 * 60,
        source: WalkSource.manual,
        notes: 'Parque',
      ),
    );

    final stored = HiveBoxes.motherWalks.get('walk-manual')!;
    expect(stored.distanceKm, 3.2);
    expect(stored.source, WalkSource.manual);
    expect(stored.points, isEmpty);
    expect(stored.notes, 'Parque');
    expect(motherWalksOnLocalDay(HiveBoxes.motherWalks.values.toList(), started), hasLength(1));
    expect(motherWalkKmOnLocalDay(HiveBoxes.motherWalks.values.toList(), started), 3.2);
  });

  test('GPS walk round-trips sampled points and source', () {
    final started = DateTime(2026, 8, 30, 9);
    final ended = started.add(const Duration(minutes: 25));
    final points = [
      WalkPoint(
        latitude: 38.7223,
        longitude: -9.1393,
        at: started,
        accuracyMeters: 6,
      ),
      WalkPoint(
        latitude: 38.7313,
        longitude: -9.1393,
        at: ended,
        accuracyMeters: 9,
      ),
    ];
    container.read(motherWalkListProvider.notifier).add(
      MotherWalk(
        id: 'walk-gps',
        startedAt: started,
        endedAt: ended,
        distanceKm: 1.0,
        durationSeconds: 25 * 60,
        source: WalkSource.gps,
        points: points,
      ),
    );

    final stored = HiveBoxes.motherWalks.get('walk-gps')!;
    expect(stored.source, WalkSource.gps);
    expect(stored.points, hasLength(2));
    expect(stored.points.first.latitude, closeTo(38.7223, 0.0001));
    expect(stored.points.last.longitude, closeTo(-9.1393, 0.0001));
  });

  test('tracker start with GPS points increases km; pause freezes it', () async {
    final tracker = container.read(walkTrackerProvider.notifier);
    final access = await tracker.start();
    expect(access, LocationAccess.granted);
    expect(container.read(walkTrackerProvider).phase, WalkPhase.running);

    final t0 = DateTime.now();
    location.controller.add(
      point(lat: 38.7223, lng: -9.1393, at: t0),
    );
    location.controller.add(
      point(lat: 38.7313, lng: -9.1393, at: t0.add(const Duration(minutes: 10))),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final runningKm = container.read(walkTrackerProvider).distanceKm;
    expect(runningKm, closeTo(1.0, 0.05));

    tracker.pause();
    expect(container.read(walkTrackerProvider).phase, WalkPhase.paused);
    location.controller.add(
      point(lat: 39.5, lng: -8.0, at: t0.add(const Duration(minutes: 20))),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(walkTrackerProvider).distanceKm, runningKm);

    final finished = tracker.finish();
    expect(finished, isNotNull);
    expect(finished!.source, WalkSource.gps);
    expect(finished.distanceKm, closeTo(runningKm, 0.0001));
    container.read(motherWalkListProvider.notifier).add(finished.copyWith(id: 'from-gps'));
    expect(HiveBoxes.motherWalks.get('from-gps')!.source, WalkSource.gps);
  });

  test('permission denied leaves tracker idle and does not save a walk', () async {
    location.access = LocationAccess.denied;
    final access = await container.read(walkTrackerProvider.notifier).start();
    expect(access, LocationAccess.denied);
    expect(container.read(walkTrackerProvider).phase, WalkPhase.idle);
    expect(HiveBoxes.motherWalks.isEmpty, isTrue);
  });

  test('killed walk draft is restored paused; corrupt draft is discarded', () {
    final t0 = DateTime(2026, 8, 30, 7);
    final engine = WalkEngine();
    engine.start(t0);
    engine.addPoint(point(lat: 38.7223, lng: -9.1393, at: t0));
    engine.addPoint(
      point(lat: 38.7313, lng: -9.1393, at: t0.add(const Duration(minutes: 12))),
    );
    HiveBoxes.settings.put(
      HiveService.walkDraftKey,
      jsonEncode({
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        'engine': engine.toJson(
          now: t0.add(const Duration(minutes: 12)),
        ),
      }),
    );

    final restoredContainer = ProviderContainer(
      overrides: [
        locationClientProvider.overrideWithValue(location),
        settingsBoxProvider.overrideWithValue(HiveBoxes.settings),
        motherWalkBoxProvider.overrideWithValue(HiveBoxes.motherWalks),
      ],
    );
    addTearDown(restoredContainer.dispose);
    final restored = restoredContainer.read(walkTrackerProvider);
    expect(restored.phase, WalkPhase.paused);
    expect(restored.recovered, isTrue);
    expect(restored.distanceKm, closeTo(1.0, 0.05));

    HiveBoxes.settings.put(HiveService.walkDraftKey, '{not-json');
    final lostContainer = ProviderContainer(
      overrides: [
        locationClientProvider.overrideWithValue(location),
        settingsBoxProvider.overrideWithValue(HiveBoxes.settings),
      ],
    );
    addTearDown(lostContainer.dispose);
    expect(lostContainer.read(walkTrackerProvider).draftLost, isTrue);
    expect(lostContainer.read(walkTrackerProvider).phase, WalkPhase.idle);
  });

  test('history timeline includes GPS walks on the start day', () {
    final day = DateTime(2026, 8, 30, 12);
    container.read(motherWalkListProvider.notifier).add(
      MotherWalk(
        id: 'hist',
        startedAt: DateTime(2026, 8, 30, 9, 15),
        endedAt: DateTime(2026, 8, 30, 9, 50),
        distanceKm: 2.4,
        durationSeconds: 35 * 60,
        source: WalkSource.gps,
      ),
    );
    container.read(motherWaterListProvider.notifier).add(
      MotherWater(id: 'w', ml: 250, at: day),
    );
    final entries = timelineForLocalDay(
      day,
      walks: HiveBoxes.motherWalks.values,
    );
    expect(entries.whereType<MotherWalkTimelineEntry>(), hasLength(1));
    expect(
      entries.whereType<MotherWalkTimelineEntry>().first.walk.source,
      WalkSource.gps,
    );
  });

  test('manual walk update keeps id; unknown id does not create a row', () {
    const id = 'edit-walk';
    final started = DateTime(2026, 8, 29, 18);
    final ended = started.add(const Duration(minutes: 20));
    final notifier = container.read(motherWalkListProvider.notifier);
    notifier.add(
      MotherWalk(
        id: id,
        startedAt: started,
        endedAt: ended,
        distanceKm: 1.5,
        durationSeconds: 20 * 60,
        source: WalkSource.manual,
      ),
    );
    notifier.update(
      MotherWalk(
        id: id,
        startedAt: started,
        endedAt: ended.add(const Duration(minutes: 5)),
        distanceKm: 1.8,
        durationSeconds: 25 * 60,
        source: WalkSource.manual,
        notes: 'depois',
      ),
    );
    notifier.update(
      MotherWalk(
        id: 'missing',
        startedAt: started,
        endedAt: ended,
        distanceKm: 9,
        durationSeconds: 10,
        source: WalkSource.manual,
      ),
    );
    expect(HiveBoxes.motherWalks.length, 1);
    final stored = HiveBoxes.motherWalks.get(id)!;
    expect(stored.distanceKm, 1.8);
    expect(stored.notes, 'depois');
  });
}
