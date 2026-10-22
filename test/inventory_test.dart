import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/providers/diaper_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/providers/wipes_defaults_provider.dart';
import 'package:cerebro/screens/stock_screen.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_inv_');
    await HiveService.initForTest(tempDir.path);
  });

  setUp(() async {
    await HiveBoxes.inventory.clear();
    await HiveBoxes.diapers.clear();
    await HiveBoxes.settings.clear();
    await HiveBoxes.recordSync.clear();
  });

  tearDownAll(() async {
    try {
      await Hive.close().timeout(const Duration(seconds: 2));
    } catch (_) {}
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  ProviderContainer container() => ProviderContainer();

  Widget wrap(Widget child) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  test('set 40 diapers and 80 wipes', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);

    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 40);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 80);
    expect(HiveBoxes.inventory.length, 2);
  });

  test('logging a diaper with both deducts drops 40/80 to 39/76', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);

    c.read(diaperListProvider.notifier).add(
      Diaper(
        id: 'd1',
        kind: DiaperKind.both,
        at: DateTime(2026, 9, 1, 10),
        wipesUsed: 4,
      ),
    );
    inventory.consumeDiaperChange(wipesUsed: 4);

    expect(c.read(diaperListProvider), hasLength(1));
    expect(c.read(diaperListProvider).single.wipesUsed, 4);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 39);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 76);
  });

  test('wet dirty both default wipe counts are 1 3 4', () {
    final c = container();
    addTearDown(c.dispose);
    final defaults = c.read(wipesDefaultsProvider);
    expect(defaults.forKind(DiaperKind.wet), 1);
    expect(defaults.forKind(DiaperKind.dirty), 3);
    expect(defaults.forKind(DiaperKind.both), 4);
  });

  test('diaper adapter persists wipesUsed', () {
    final at = DateTime(2026, 9, 1, 10);
    HiveBoxes.diapers.put(
      'd-wipes',
      Diaper(id: 'd-wipes', kind: DiaperKind.dirty, at: at, wipesUsed: 3),
    );
    expect(HiveBoxes.diapers.get('d-wipes')!.wipesUsed, 3);
  });

  test('wipe defaults persist in Hive settings', () {
    final c = container();
    addTearDown(c.dispose);
    c.read(wipesDefaultsProvider.notifier).setForKind(DiaperKind.wet, 2);
    c.read(wipesDefaultsProvider.notifier).setForKind(DiaperKind.dirty, 5);
    c.read(wipesDefaultsProvider.notifier).setForKind(DiaperKind.both, 6);
    expect(HiveBoxes.settings.get(HiveService.wipesDefaultWetKey), 2);
    expect(HiveBoxes.settings.get(HiveService.wipesDefaultDirtyKey), 5);
    expect(HiveBoxes.settings.get(HiveService.wipesDefaultBothKey), 6);

    c.dispose();
    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(next.read(wipesDefaultsProvider).wet, 2);
    expect(next.read(wipesDefaultsProvider).dirty, 5);
    expect(next.read(wipesDefaultsProvider).both, 6);
  });

  test('delete restores the same wipesUsed', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 10);
    inventory.setQuantity(InventoryKind.wipes, 20);
    c.read(diaperListProvider.notifier).add(
      Diaper(
        id: 'd-del',
        kind: DiaperKind.dirty,
        at: DateTime(2026, 5, 1, 11),
        wipesUsed: 3,
      ),
    );
    inventory.consumeDiaperChange(wipesUsed: 3);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 9);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 17);

    final stored = HiveBoxes.diapers.get('d-del')!;
    c.read(diaperListProvider.notifier).remove('d-del');
    inventory.restoreDiaperChange(wipesUsed: stored.wipesUsed);
    expect(HiveBoxes.diapers.get('d-del'), isNull);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 10);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 20);
  });

  test('not enough wipes clamps to 0 and reports insufficient', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 5);
    inventory.setQuantity(InventoryKind.wipes, 2);
    final insufficient = inventory.consumeDiaperChange(wipesUsed: 4);
    expect(insufficient, isTrue);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 4);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 0);
  });

  test('add pack +42 diapers after a use becomes 81', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);
    inventory.consume(InventoryKind.diaper);
    inventory.consume(InventoryKind.wipes);
    inventory.addPack(InventoryKind.diaper, 42);

    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 81);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 79);
  });

  test('quantity at or below threshold is low', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 12);
    inventory.setQuantity(InventoryKind.wipes, 20);
    expect(inventory.itemFor(InventoryKind.diaper)!.isLow, isTrue);
    expect(inventory.itemFor(InventoryKind.wipes)!.isLow, isTrue);

    inventory.setQuantity(InventoryKind.diaper, 13);
    expect(inventory.itemFor(InventoryKind.diaper)!.isLow, isFalse);
  });

  test('consume does not go below 0 and skips unset stock', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.consume(InventoryKind.diaper);
    expect(inventory.itemFor(InventoryKind.diaper), isNull);

    inventory.setQuantity(InventoryKind.diaper, 1);
    inventory.consume(InventoryKind.diaper, count: 5);
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 0);
  });

  test('existing diaper add still works without touching stock', () {
    final c = container();
    addTearDown(c.dispose);
    c.read(diaperListProvider.notifier).add(
      Diaper(id: 'plain', kind: DiaperKind.wet, at: DateTime(2026, 9, 1, 8)),
    );
    expect(c.read(diaperListProvider).single.id, 'plain');
    expect(c.read(inventoryListProvider), isEmpty);
  });

  testWidgets(
    'Stock screen shows wipe defaults and Stock baixo',
    timeout: const Timeout(Duration(seconds: 20)),
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      await tester.pumpWidget(wrap(const StockScreen()));
      await tester.pump();
      expect(find.text('Toalhitas por troca'), findsOneWidget);
      expect(find.text('Molhada'), findsOneWidget);
      expect(find.text('Suja'), findsOneWidget);
      expect(find.text('Ambos'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      final scope = ProviderScope.containerOf(
        tester.element(find.byType(StockScreen)),
      );
      scope.read(inventoryListProvider.notifier).setQuantity(
        InventoryKind.diaper,
        12,
      );
      scope.read(inventoryListProvider.notifier).setQuantity(
        InventoryKind.wipes,
        35,
      );
      await tester.pump();

      expect(find.text('Stock baixo'), findsWidgets);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('35'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
