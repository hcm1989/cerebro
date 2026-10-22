import 'dart:io';

import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/providers/diaper_provider.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/providers/sleep_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_hist_');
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

  test('delete feeding removes the Hive row', () {
    final feeding = Feeding(
      id: 'f-del',
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      at: DateTime(2026, 5, 1, 10),
    );
    container.read(feedingListProvider.notifier).add(feeding);
    expect(HiveBoxes.feedings.get('f-del'), isNotNull);
    container.read(feedingListProvider.notifier).remove('f-del');
    expect(HiveBoxes.feedings.get('f-del'), isNull);
  });

  test('delete in-progress sleep clears the session', () {
    container.read(sleepListProvider.notifier).add(
      SleepSession(id: 'sleep-open', start: DateTime(2026, 5, 1, 1)),
    );
    expect(HiveBoxes.sleeps.get('sleep-open')!.end, isNull);
    container.read(sleepListProvider.notifier).remove('sleep-open');
    expect(HiveBoxes.sleeps.get('sleep-open'), isNull);
  });

  test('delete diaper restores stock when it was set', () {
    final inventory = container.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 10);
    inventory.setQuantity(InventoryKind.wipes, 20);
    inventory.consumeDiaperChange(wipesUsed: 1);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 9);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 19);

    container.read(diaperListProvider.notifier).add(
      Diaper(
        id: 'd-del',
        kind: DiaperKind.wet,
        at: DateTime(2026, 5, 1, 11),
        wipesUsed: 1,
      ),
    );
    container.read(diaperListProvider.notifier).remove('d-del');
    inventory.restoreDiaperChange(wipesUsed: 1);
    expect(HiveBoxes.diapers.get('d-del'), isNull);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 10);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 20);
  });
}
