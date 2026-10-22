import 'dart:io';

import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/providers/baby_profile_provider.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/providers/weight_provider.dart';
import 'package:cerebro/services/baby_migration.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_multi_');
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

  BabyProfile benjamin() {
    return BabyProfile(
      id: '',
      name: 'Benjamin',
      birthDate: DateTime(2026, 3, 10),
      sex: BabySex.male,
      gestationalWeeks: 37,
    );
  }

  test('first baby keeps current id so existing history can attach', () {
    final saved = container.read(babyListProvider.notifier).save(benjamin());
    expect(saved.id, HiveService.currentBabyProfileKey);
    expect(container.read(activeBabyIdProvider), saved.id);
    expect(container.read(babyProfileProvider)?.name, 'Benjamin');
  });

  test('second baby gets a new id and both stay listed', () {
    container.read(babyListProvider.notifier).save(benjamin());
    final twin = container.read(babyListProvider.notifier).save(
      BabyProfile(
        id: '',
        name: 'Clara',
        birthDate: DateTime(2026, 3, 10),
        sex: BabySex.female,
        gestationalWeeks: 37,
      ),
    );
    expect(twin.id, isNot(HiveService.currentBabyProfileKey));
    expect(twin.id, isNotEmpty);
    final names = container.read(babyListProvider).map((b) => b.name).toList();
    expect(names, containsAll(['Benjamin', 'Clara']));
    expect(container.read(activeBabyIdProvider), twin.id);
  });

  test('migrates unscoped rows onto the current baby', () {
    final baby = container.read(babyListProvider.notifier).save(benjamin());
    HiveBoxes.feedings.put(
      'legacy',
      Feeding(
        id: 'legacy',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 600,
        at: DateTime(2026, 4, 1, 8),
      ),
    );
    migrateExistingRowsToActiveBaby();
    expect(HiveBoxes.feedings.get('legacy')!.babyId, baby.id);
  });

  test('charts and lists never mix two babies', () {
    final first = container.read(babyListProvider.notifier).save(benjamin());
    container.read(feedingListProvider.notifier).add(
      Feeding(
        id: 'b1',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 480,
        at: DateTime(2026, 4, 1, 8),
        babyId: first.id,
      ),
    );

    final twin = container.read(babyListProvider.notifier).save(
      BabyProfile(
        id: '',
        name: 'Clara',
        birthDate: DateTime(2026, 3, 10),
        sex: BabySex.female,
        gestationalWeeks: 37,
      ),
    );
    container.read(feedingListProvider.notifier).add(
      Feeding(
        id: 'b2',
        kind: FeedingKind.bottle,
        side: BreastSide.none,
        durationSeconds: 0,
        quantityMl: 90,
        at: DateTime(2026, 4, 1, 9),
        babyId: twin.id,
      ),
    );

    expect(container.read(activeBabyIdProvider), twin.id);
    var feedings = container.read(feedingListProvider);
    expect(feedings, hasLength(1));
    expect(feedings.single.id, 'b2');

    container.read(activeBabyIdProvider.notifier).setId(first.id);
    feedings = container.read(feedingListProvider);
    expect(feedings, hasLength(1));
    expect(feedings.single.id, 'b1');
  });

  test('mother weights stay visible across babies', () {
    final first = container.read(babyListProvider.notifier).save(benjamin());
    container.read(weightListProvider.notifier).add(
      WeightEntry(
        id: 'm1',
        kg: 62,
        subject: WeightSubject.mother,
        date: DateTime(2026, 4, 1),
      ),
    );
    container.read(weightListProvider.notifier).add(
      WeightEntry(
        id: 'bb1',
        kg: 3.4,
        subject: WeightSubject.baby,
        date: DateTime(2026, 4, 1),
        babyId: first.id,
      ),
    );
    final twin = container.read(babyListProvider.notifier).save(
      BabyProfile(
        id: '',
        name: 'Clara',
        birthDate: DateTime(2026, 3, 10),
        gestationalWeeks: 37,
      ),
    );
    container.read(activeBabyIdProvider.notifier).setId(twin.id);
    final weights = container.read(weightListProvider);
    expect(
      weights.where((w) => w.subject == WeightSubject.mother),
      hasLength(1),
    );
    expect(weights.where((w) => w.subject == WeightSubject.baby), isEmpty);

    container.read(activeBabyIdProvider.notifier).setId(first.id);
    final again = container.read(weightListProvider);
    expect(again.where((w) => w.id == 'bb1'), hasLength(1));
    expect(again.where((w) => w.id == 'm1'), hasLength(1));
  });

  test('shared stock is family-wide; off is per baby', () {
    container.read(babyListProvider.notifier).save(benjamin());
    final inventory = container.read(inventoryListProvider.notifier);
    expect(container.read(stockSharedProvider), isTrue);
    inventory.setQuantity(InventoryKind.diaper, 40);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 40);

    final twin = container.read(babyListProvider.notifier).save(
      BabyProfile(
        id: '',
        name: 'Clara',
        birthDate: DateTime(2026, 3, 10),
        gestationalWeeks: 37,
      ),
    );
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 40);

    container.read(stockSharedProvider.notifier).setShared(false);
    expect(container.read(stockSharedProvider), isFalse);
    expect(container.read(inventoryListProvider), isEmpty);
    final perBaby = container.read(inventoryListProvider.notifier);
    expect(perBaby.itemFor(InventoryKind.diaper), isNull);

    perBaby.setQuantity(InventoryKind.diaper, 12);
    expect(perBaby.itemFor(InventoryKind.diaper)!.quantity, 12);
    expect(perBaby.itemFor(InventoryKind.diaper)!.babyId, twin.id);

    container.read(activeBabyIdProvider.notifier).setId(
      HiveService.currentBabyProfileKey,
    );
    expect(container.read(inventoryListProvider), isEmpty);
    expect(
      container.read(inventoryListProvider.notifier).itemFor(InventoryKind.diaper),
      isNull,
    );
  });
}
