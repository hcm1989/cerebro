import 'dart:convert';
import 'dart:io';

import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/mother_walk.dart';
import 'package:cerebro/models/sync_meta.dart';
import 'package:cerebro/providers/sync_meta_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/services/remote_mappers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_sync_');
    await HiveService.initForTest(tempDir.path);
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('SyncMeta adapter typeId is 17', () {
    expect(SyncMetaAdapter().typeId, 17);
  });

  test('initForTest opens record_sync box', () {
    expect(Hive.isBoxOpen(HiveService.recordSyncBox), isTrue);
  });

  test('Feeding payload round-trips through JSON', () {
    final feeding = Feeding(
      id: 'feed-1',
      kind: FeedingKind.bottle,
      side: BreastSide.none,
      durationSeconds: 420,
      quantityMl: 120,
      at: DateTime(2026, 8, 30, 10, 15, 30),
      notes: 'ok',
    );
    final json = RemoteMappers.feedingToJson(feeding);
    expect(json['kind'], 'bottle');
    expect(json['side'], 'none');
    expect(json['at'], feeding.at.toIso8601String());
    final encoded = jsonEncode(json);
    final restored = RemoteMappers.feedingFromJson(jsonDecode(encoded));
    expect(restored, feeding);
    expect(
      RemoteMappers.payloadFromJson(SyncCollections.feeding, json),
      feeding,
    );
  });

  test('MotherWalk payload round-trips sampled points', () {
    final started = DateTime(2026, 8, 30, 9);
    final ended = started.add(const Duration(minutes: 25));
    final walk = MotherWalk(
      id: 'walk-gps',
      startedAt: started,
      endedAt: ended,
      distanceKm: 1.0,
      durationSeconds: 25 * 60,
      source: WalkSource.gps,
      points: [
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
      ],
      notes: 'Parque',
    );
    final json = RemoteMappers.motherWalkToJson(walk);
    expect(json['source'], 'gps');
    expect(json['points'], hasLength(2));
    expect((json['points'] as List).first['at'], started.toIso8601String());
    final encoded = jsonEncode(json);
    final restored = RemoteMappers.motherWalkFromJson(jsonDecode(encoded));
    expect(restored, walk);
    expect(restored.points.first.latitude, closeTo(38.7223, 0.0001));
    expect(restored.points.last.longitude, closeTo(-9.1393, 0.0001));
  });

  test('newer remote wins; equal timestamp does not apply', () {
    final local = DateTime.utc(2026, 8, 30, 10);
    final older = DateTime.utc(2026, 8, 30, 9);
    final newer = DateTime.utc(2026, 8, 30, 11);
    expect(applyRemoteIfNewer(null, local), isTrue);
    expect(applyRemoteIfNewer(local, newer), isTrue);
    expect(applyRemoteIfNewer(local, older), isFalse);
    expect(applyRemoteIfNewer(local, local), isFalse);
  });

  test('equal record_id+collection does not duplicate', () {
    final store = <String, Map<String, dynamic>>{};
    final olderAt = DateTime.utc(2026, 8, 30, 10);
    final newerAt = DateTime.utc(2026, 8, 30, 11);
    final older = RemoteMappers.toRemoteDocument(
      collection: SyncCollections.feeding,
      recordId: 'feed-1',
      updatedAt: olderAt,
      createdBy: 'u1',
      createdByName: 'Ana',
      deleted: false,
      payload: RemoteMappers.feedingToJson(
        Feeding(
          id: 'feed-1',
          kind: FeedingKind.breast,
          side: BreastSide.left,
          durationSeconds: 300,
          at: DateTime(2026, 8, 30, 8),
        ),
      ),
    );
    final newer = RemoteMappers.toRemoteDocument(
      collection: SyncCollections.feeding,
      recordId: 'feed-1',
      updatedAt: newerAt,
      createdBy: 'u2',
      createdByName: 'Rui',
      deleted: false,
      payload: RemoteMappers.feedingToJson(
        Feeding(
          id: 'feed-1',
          kind: FeedingKind.breast,
          side: BreastSide.right,
          durationSeconds: 360,
          at: DateTime(2026, 8, 30, 8),
        ),
      ),
    );

    RemoteMappers.upsertDocument(store, older);
    RemoteMappers.upsertDocument(store, older);
    expect(store, hasLength(1));
    expect(applyRemoteIfNewer(olderAt, newerAt), isTrue);
    RemoteMappers.upsertDocument(store, newer);
    expect(store, hasLength(1));
    final kept = store.values.single;
    expect(kept['record_id'], 'feed-1');
    expect(kept['collection'], SyncCollections.feeding);
    expect(kept['updated_at'], newerAt.toIso8601String());
    expect(kept['created_by_name'], 'Rui');
    expect((kept['payload'] as Map)['side'], 'right');
  });

  test('SyncMeta put/get/remove; same id does not duplicate; markDirty', () {
    final notifier = container.read(syncMetaListProvider.notifier);
    final t1 = DateTime(2026, 8, 30, 10);
    notifier.put(
      SyncMeta(
        id: 'feed-1',
        collection: SyncCollections.feeding,
        updatedAt: t1,
        createdById: 'u1',
        createdByName: 'Ana',
        deleted: false,
        dirty: true,
      ),
    );
    notifier.put(
      SyncMeta(
        id: 'feed-1',
        collection: SyncCollections.feeding,
        updatedAt: t1.add(const Duration(minutes: 1)),
        createdById: 'u1',
        createdByName: 'Ana',
        deleted: false,
        dirty: false,
      ),
    );

    expect(HiveBoxes.recordSync.length, 1);
    expect(notifier.get('feed-1')!.dirty, isFalse);
    expect(notifier.get('feed-1')!.collection, SyncCollections.feeding);

    notifier.markDirty(
      id: 'feed-1',
      collection: SyncCollections.feeding,
      createdById: 'u1',
      createdByName: 'Ana',
    );
    final dirty = notifier.get('feed-1')!;
    expect(dirty.dirty, isTrue);
    expect(dirty.createdByName, 'Ana');
    expect(HiveBoxes.recordSync.length, 1);

    notifier.remove('feed-1');
    expect(HiveBoxes.recordSync.length, 0);
    expect(notifier.get('feed-1'), isNull);
  });

  test('remote document map uses snake_case fields and ISO-8601', () {
    final at = DateTime.utc(2026, 8, 30, 12, 0, 0);
    final feeding = Feeding(
      id: 'feed-doc',
      kind: FeedingKind.breast,
      side: BreastSide.both,
      durationSeconds: 600,
      at: DateTime(2026, 8, 30, 7),
    );
    final doc = RemoteDocument(
      collection: SyncCollections.feeding,
      recordId: feeding.id,
      updatedAt: at,
      createdBy: 'u1',
      createdByName: 'Ana',
      deleted: false,
      payload: RemoteMappers.feedingToJson(feeding),
    ).toJson();
    expect(doc.keys, containsAll(<String>[
      'collection',
      'record_id',
      'updated_at',
      'created_by',
      'created_by_name',
      'deleted',
      'payload',
    ]));
    expect(doc['updated_at'], at.toIso8601String());
    final encoded = jsonEncode(doc);
    final restored = RemoteDocument.fromJson(jsonDecode(encoded));
    expect(restored.recordId, feeding.id);
    expect(restored.payload['kind'], 'breast');
  });
}
