import 'dart:io';

import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/models/care_origin.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/providers/creche_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/creche_place.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  test('place filter and counts keep home and creche apart', () {
    expect(
      matchesHistoryPlace(isCreche: true, place: HistoryPlace.creche),
      isTrue,
    );
    expect(
      matchesHistoryPlace(isCreche: true, place: HistoryPlace.home),
      isFalse,
    );
    expect(
      matchesHistoryPlace(isCreche: false, place: HistoryPlace.all),
      isTrue,
    );
    final counts = countCarePlaces([false, true, true]);
    expect(counts.home, 1);
    expect(counts.creche, 2);
    expect(counts.hasCreche, isTrue);
    expect(diaperStockBin(creche: true), DiaperStockBin.creche);
    expect(diaperStockBin(creche: false), DiaperStockBin.home);
  });

  test('creche diaper stock does not change home stock', () async {
    final temp = await Directory.systemTemp.createTemp('cerebro_creche_');
    addTearDown(() async {
      await Hive.close();
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });
    await HiveService.initForTest(temp.path);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final home = container.read(inventoryListProvider.notifier);
    home.setQuantity(InventoryKind.diaper, 10);
    home.setQuantity(InventoryKind.wipes, 20);

    final daycare = container.read(crecheStockProvider.notifier);
    daycare.setDiapers(4);
    daycare.setWipes(8);
    final hitZero = daycare.consumeChange(wipes: 1);

    expect(hitZero, isFalse);
    expect(container.read(crecheStockProvider).diapers, 3);
    expect(container.read(crecheStockProvider).wipes, 7);
    expect(home.itemFor(InventoryKind.diaper)!.quantity, 10);
    expect(home.itemFor(InventoryKind.wipes)!.quantity, 20);

    daycare.restoreChange(wipes: 1);
    expect(container.read(crecheStockProvider).diapers, 4);
    expect(container.read(crecheStockProvider).wipes, 8);
    expect(home.itemFor(InventoryKind.diaper)!.quantity, 10);
  });

  test('creche origin stays on the active baby', () async {
    final temp = await Directory.systemTemp.createTemp('cerebro_creche_baby_');
    addTearDown(() async {
      await Hive.close();
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });
    await HiveService.initForTest(temp.path);
    await HiveBoxes.babyProfiles.put(
      'baby-a',
      BabyProfile(id: 'baby-a', name: 'A', birthDate: DateTime(2026, 1, 1)),
    );
    await HiveBoxes.settings.put(HiveService.activeBabyIdKey, 'baby-a');
    HiveBoxes.careOrigins.put(
      'mark-a',
      const CareOrigin(id: 'mark-a', recordId: 'feed-a', babyId: 'baby-a'),
    );
    HiveBoxes.careOrigins.put(
      'mark-b',
      const CareOrigin(id: 'mark-b', recordId: 'feed-b', babyId: 'baby-b'),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final marks = container.read(careOriginListProvider);
    expect(marks, hasLength(1));
    expect(marks.single.recordId, 'feed-a');
  });

  test('reaching zero creche diapers is reported without touching home', () async {
    final temp = await Directory.systemTemp.createTemp('cerebro_creche_zero_');
    addTearDown(() async {
      await Hive.close();
      if (await temp.exists()) {
        await temp.delete(recursive: true);
      }
    });
    await HiveService.initForTest(temp.path);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final home = container.read(inventoryListProvider.notifier);
    home.setQuantity(InventoryKind.diaper, 6);
    final daycare = container.read(crecheStockProvider.notifier);
    daycare.setDiapers(1);
    daycare.setWipes(3);
    expect(daycare.consumeChange(wipes: 1), isTrue);
    expect(container.read(crecheStockProvider).diapers, 0);
    expect(home.itemFor(InventoryKind.diaper)!.quantity, 6);
  });
}
