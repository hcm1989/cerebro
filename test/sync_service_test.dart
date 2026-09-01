import 'dart:io';

import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/services/remote_mappers.dart';
import 'package:cerebro/services/sync_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  Map<String, dynamic> feedingDoc({
    required String id,
    required DateTime updatedAt,
    required BreastSide side,
    String createdBy = 'u1',
    String createdByName = 'Ana',
    bool deleted = false,
  }) {
    return RemoteMappers.toRemoteDocument(
      collection: SyncCollections.feeding,
      recordId: id,
      updatedAt: updatedAt,
      createdBy: createdBy,
      createdByName: createdByName,
      deleted: deleted,
      payload: RemoteMappers.feedingToJson(
        Feeding(
          id: id,
          kind: FeedingKind.breast,
          side: side,
          durationSeconds: 300,
          at: DateTime(2026, 8, 30, 8),
        ),
      ),
    );
  }

  test('newer wins; same id is not duplicated', () {
    final store = <String, Map<String, dynamic>>{};
    final olderAt = DateTime.utc(2026, 8, 30, 10);
    final newerAt = DateTime.utc(2026, 8, 30, 11);
    final older = feedingDoc(
      id: 'feed-1',
      updatedAt: olderAt,
      side: BreastSide.left,
    );
    final newer = feedingDoc(
      id: 'feed-1',
      updatedAt: newerAt,
      side: BreastSide.right,
      createdBy: 'u2',
      createdByName: 'Rui',
    );

    expect(SyncService.applyLastWriteWins(store, older), isTrue);
    expect(SyncService.applyLastWriteWins(store, older), isFalse);
    expect(store, hasLength(1));

    expect(SyncService.applyLastWriteWins(store, newer), isTrue);
    expect(store, hasLength(1));
    final kept = store.values.single;
    expect(kept['record_id'], 'feed-1');
    expect(kept['collection'], SyncCollections.feeding);
    expect(kept['updated_at'], newerAt.toIso8601String());
    expect(kept['created_by_name'], 'Rui');
    expect((kept['payload'] as Map)['side'], 'right');
  });

  test('older update does not replace a newer record', () {
    final store = <String, Map<String, dynamic>>{};
    final newerAt = DateTime.utc(2026, 8, 30, 12);
    final olderAt = DateTime.utc(2026, 8, 30, 9);
    expect(
      SyncService.applyLastWriteWins(
        store,
        feedingDoc(id: 'feed-1', updatedAt: newerAt, side: BreastSide.both),
      ),
      isTrue,
    );
    expect(
      SyncService.applyLastWriteWins(
        store,
        feedingDoc(id: 'feed-1', updatedAt: olderAt, side: BreastSide.left),
      ),
      isFalse,
    );
    expect(store, hasLength(1));
    expect((store.values.single['payload'] as Map)['side'], 'both');
  });

  test('equal timestamp does not apply and does not duplicate', () {
    final store = <String, Map<String, dynamic>>{};
    final at = DateTime.utc(2026, 8, 30, 10);
    final first = feedingDoc(id: 'feed-1', updatedAt: at, side: BreastSide.left);
    final same = feedingDoc(
      id: 'feed-1',
      updatedAt: at,
      side: BreastSide.right,
      createdByName: 'Rui',
    );
    expect(SyncService.applyLastWriteWins(store, first), isTrue);
    expect(SyncService.applyLastWriteWins(store, same), isFalse);
    expect(store, hasLength(1));
    expect((store.values.single['payload'] as Map)['side'], 'left');
  });

  test('different record ids stay distinct', () {
    final store = <String, Map<String, dynamic>>{};
    final at = DateTime.utc(2026, 8, 30, 10);
    expect(
      SyncService.applyLastWriteWins(
        store,
        feedingDoc(id: 'feed-1', updatedAt: at, side: BreastSide.left),
      ),
      isTrue,
    );
    expect(
      SyncService.applyLastWriteWins(
        store,
        feedingDoc(id: 'feed-2', updatedAt: at, side: BreastSide.right),
      ),
      isTrue,
    );
    expect(store, hasLength(2));
    expect(store.keys, containsAll(<String>['feeding|feed-1', 'feeding|feed-2']));
  });

  test('unsigned syncNow stays signedOut and does not touch connectivity', () async {
    var connectivityChecks = 0;
    final service = SyncService(
      currentUser: () => null,
      checkConnectivity: () async {
        connectivityChecks++;
        return [ConnectivityResult.wifi];
      },
    );
    await service.syncNow();
    expect(service.status, SyncStatus.signedOut);
    expect(connectivityChecks, 0);
    service.dispose();
  });

  group('Hive last-write-wins', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('cerebro_sync_svc_');
      await HiveService.initForTest(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      try {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      } on FileSystemException {
        // Windows can keep a handle open briefly after Hive.close.
      }
    });

    test('newer remote feeding replaces local; same id is not duplicated', () {
      final service = SyncService();
      final olderAt = DateTime.utc(2026, 8, 30, 10);
      final newerAt = DateTime.utc(2026, 8, 30, 11);
      final older = RemoteDocument.fromJson(
        feedingDoc(id: 'feed-1', updatedAt: olderAt, side: BreastSide.left),
      );
      final newer = RemoteDocument.fromJson(
        feedingDoc(
          id: 'feed-1',
          updatedAt: newerAt,
          side: BreastSide.right,
          createdByName: 'Rui',
        ),
      );

      expect(service.applyRemoteDocument(older), isTrue);
      expect(HiveBoxes.feedings.length, 1);
      expect(HiveBoxes.feedings.get('feed-1')!.side, BreastSide.left);
      expect(HiveBoxes.recordSync.length, 1);

      expect(service.applyRemoteDocument(older), isFalse);
      expect(HiveBoxes.feedings.length, 1);

      expect(service.applyRemoteDocument(newer), isTrue);
      expect(HiveBoxes.feedings.length, 1);
      expect(HiveBoxes.recordSync.length, 1);
      expect(HiveBoxes.feedings.get('feed-1')!.side, BreastSide.right);
      final meta = HiveBoxes.recordSync.get('feed-1')!;
      expect(meta.dirty, isFalse);
      expect(meta.createdByName, 'Rui');
      expect(meta.updatedAt.toUtc(), newerAt);
      service.dispose();
    });

    test('deleted remote tombstone removes the hive row', () {
      final service = SyncService();
      final olderAt = DateTime.utc(2026, 8, 30, 10);
      final newerAt = DateTime.utc(2026, 8, 30, 12);
      expect(
        service.applyRemoteDocument(
          RemoteDocument.fromJson(
            feedingDoc(id: 'feed-1', updatedAt: olderAt, side: BreastSide.left),
          ),
        ),
        isTrue,
      );
      expect(HiveBoxes.feedings.length, 1);

      expect(
        service.applyRemoteDocument(
          RemoteDocument.fromJson(
            feedingDoc(
              id: 'feed-1',
              updatedAt: newerAt,
              side: BreastSide.left,
              deleted: true,
            ),
          ),
        ),
        isTrue,
      );
      expect(HiveBoxes.feedings.length, 0);
      expect(HiveBoxes.recordSync.length, 1);
      expect(HiveBoxes.recordSync.get('feed-1')!.deleted, isTrue);
      service.dispose();
    });
  });
}
