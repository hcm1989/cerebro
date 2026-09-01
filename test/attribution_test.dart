import 'dart:io';

import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/sync_meta.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/services/attribution.dart';
import 'package:cerebro/services/auth_service.dart';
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
    tempDir = await Directory.systemTemp.createTemp('cerebro_attr_');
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

  test('touch writes meta', () {
    final before = DateTime.now().subtract(const Duration(seconds: 1));
    Attribution.touch('feed-1', SyncCollections.feeding);
    final meta = HiveBoxes.recordSync.get('feed-1');
    expect(meta, isNotNull);
    expect(meta!.id, 'feed-1');
    expect(meta.collection, SyncCollections.feeding);
    expect(meta.dirty, isTrue);
    expect(meta.deleted, isFalse);
    expect(meta.createdById, isEmpty);
    expect(meta.createdByName, isEmpty);
    expect(meta.updatedAt.isAfter(before) || meta.updatedAt.isAtSameMomentAs(before), isTrue);
    expect(HiveBoxes.recordSync.length, 1);
  });

  test('touch with user records createdBy; update preserves it', () {
    const user = AuthUser(id: 'u1', email: 'ana@example.com', displayName: 'Ana');
    Attribution.touch(
      'feed-2',
      SyncCollections.feeding,
      user: user,
    );
    var meta = HiveBoxes.recordSync.get('feed-2')!;
    expect(meta.createdById, 'u1');
    expect(meta.createdByName, 'Ana');
    expect(meta.dirty, isTrue);

    final firstUpdatedAt = meta.updatedAt;
    Attribution.touch(
      'feed-2',
      SyncCollections.feeding,
      updatedAt: firstUpdatedAt.add(const Duration(minutes: 1)),
    );
    meta = HiveBoxes.recordSync.get('feed-2')!;
    expect(HiveBoxes.recordSync.length, 1);
    expect(meta.createdById, 'u1');
    expect(meta.createdByName, 'Ana');
    expect(meta.dirty, isTrue);
    expect(meta.updatedAt.isAfter(firstUpdatedAt), isTrue);
  });

  test('add() records attribution; unknown update does not insert', () {
    const id = 'feed-add';
    container.read(feedingListProvider.notifier).add(
      Feeding(
        id: id,
        kind: FeedingKind.bottle,
        side: BreastSide.none,
        durationSeconds: 60,
        quantityMl: 90,
        at: DateTime(2026, 8, 30, 10),
      ),
    );

    expect(HiveBoxes.feedings.length, 1);
    final meta = HiveBoxes.recordSync.get(id);
    expect(meta, isNotNull);
    expect(meta!.collection, SyncCollections.feeding);
    expect(meta.dirty, isTrue);
    expect(meta.createdById, isEmpty);
    expect(meta.createdByName, isEmpty);

    container.read(feedingListProvider.notifier).update(
      Feeding(
        id: 'missing-feed',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 120,
        at: DateTime(2026, 8, 30, 11),
      ),
    );
    expect(HiveBoxes.feedings.length, 1);
    expect(HiveBoxes.recordSync.get('missing-feed'), isNull);
  });

  test('markDeleted writes a dirty tombstone', () {
    Attribution.touch(
      'feed-del',
      SyncCollections.feeding,
      user: const AuthUser(id: 'u1', email: 'ana@example.com', displayName: 'Ana'),
    );
    Attribution.markDeleted('feed-del', SyncCollections.feeding);
    final meta = HiveBoxes.recordSync.get('feed-del')!;
    expect(HiveBoxes.recordSync.length, 1);
    expect(meta.deleted, isTrue);
    expect(meta.dirty, isTrue);
    expect(meta.createdById, 'u1');
    expect(meta.createdByName, 'Ana');
    expect(meta.collection, SyncCollections.feeding);
  });

  test('you-label helper', () {
    expect(
      Attribution.youLabelFor(
        createdByName: 'Ana',
        createdById: 'u1',
        currentUserId: 'u1',
        currentUserName: 'Ana',
        youLabel: 'You',
      ),
      'You',
    );
    expect(
      Attribution.youLabelFor(
        createdByName: 'Ana',
        createdById: 'u1',
        currentUserId: 'u1',
        currentUserName: 'Ana',
        youLabel: 'Tu',
      ),
      'Tu',
    );
    expect(
      Attribution.youLabelFor(
        createdByName: 'Rui',
        createdById: 'u2',
        currentUserId: 'u1',
        currentUserName: 'Ana',
        youLabel: 'You',
      ),
      'Rui',
    );
    expect(
      Attribution.youLabelFor(
        createdByName: 'Ana',
        createdById: 'u1',
        currentUserId: null,
        currentUserName: null,
        youLabel: 'You',
      ),
      isNull,
    );
    expect(
      Attribution.youLabelFor(
        createdByName: 'Ana',
        createdById: 'u1',
        currentUserId: '',
        youLabel: 'You',
      ),
      isNull,
    );
    expect(
      Attribution.youLabelFor(
        createdByName: '',
        currentUserId: 'u1',
        currentUserName: 'Ana',
        youLabel: 'You',
      ),
      isNull,
    );
  });

  test('nameOf prefers displayName then email', () {
    expect(
      Attribution.nameOf(
        const AuthUser(id: 'u1', email: 'a@b.com', displayName: 'Ana'),
      ),
      'Ana',
    );
    expect(
      Attribution.nameOf(const AuthUser(id: 'u1', email: 'a@b.com')),
      'a@b.com',
    );
    expect(Attribution.nameOf(null), isEmpty);
  });

  test('SyncMeta adapter typeId is 17', () {
    expect(SyncMetaAdapter().typeId, 17);
  });
}
