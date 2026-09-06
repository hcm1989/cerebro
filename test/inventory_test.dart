import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/providers/diaper_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/screens/diaper_form_screen.dart';
import 'package:cerebro/screens/stock_screen.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:cerebro/widgets/inventory_stock_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_inv_');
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

  ProviderContainer container() => ProviderContainer();

  Widget wrap(Widget child) {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => child),
      ],
    );
    return ProviderScope(
      child: MaterialApp.router(
        theme: AppTheme.dark,
        locale: const Locale('pt', 'PT'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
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

  test('logging a diaper with both deducts drops 40/80 to 39/79', () {
    final c = container();
    addTearDown(c.dispose);
    final inventory = c.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);

    c.read(diaperListProvider.notifier).add(
      Diaper(id: 'd1', kind: DiaperKind.both, at: DateTime(2026, 9, 1, 10)),
    );
    inventory.consume(InventoryKind.diaper);
    inventory.consume(InventoryKind.wipes);

    expect(c.read(diaperListProvider), hasLength(1));
    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 39);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 79);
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

  testWidgets('Home/Stock shows Stock baixo when quantity is low', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(wrap(const StockScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não definiu stock'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(StockScreen)),
    );
    container.read(inventoryListProvider.notifier).setQuantity(
      InventoryKind.diaper,
      12,
    );
    container.read(inventoryListProvider.notifier).setQuantity(
      InventoryKind.wipes,
      35,
    );
    await tester.pumpAndSettle();

    expect(find.text('Stock baixo'), findsWidgets);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home stock row shows Stock baixo', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      wrap(const Scaffold(body: InventoryStockRow())),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(InventoryStockRow)),
    );
    container.read(inventoryListProvider.notifier).setQuantity(
      InventoryKind.diaper,
      12,
    );
    container.read(inventoryListProvider.notifier).setQuantity(
      InventoryKind.wipes,
      35,
    );
    await tester.pumpAndSettle();
    expect(find.text('Stock baixo'), findsOneWidget);
    expect(find.textContaining('Fraldas: 12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('diaper form deducts stock unless Descontar is off', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(wrap(const DiaperFormScreen()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DiaperFormScreen)),
    );
    final inventory = container.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);

    expect(find.text('Descontar do stock'), findsOneWidget);
    expect(find.text('Toalhitas'), findsOneWidget);

    await tester.tap(find.text('Molhada'));
    await tester.pumpAndSettle();

    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 39);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 79);
  });

  testWidgets('unchecking Descontar leaves stock unchanged', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(wrap(const DiaperFormScreen()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(DiaperFormScreen)),
    );
    final inventory = container.read(inventoryListProvider.notifier);
    inventory.setQuantity(InventoryKind.diaper, 40);
    inventory.setQuantity(InventoryKind.wipes, 80);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Molhada'));
    await tester.pumpAndSettle();

    expect(inventory.itemFor(InventoryKind.diaper)!.quantity, 40);
    expect(inventory.itemFor(InventoryKind.wipes)!.quantity, 80);
    expect(container.read(diaperListProvider), hasLength(1));
  });
}
