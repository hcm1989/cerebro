import 'dart:io';

import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/formula_stock.dart';
import 'package:cerebro/models/inventory_item.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/formula_stock_provider.dart';
import 'package:cerebro/providers/inventory_provider.dart';
import 'package:cerebro/screens/stock_screen.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:cerebro/widgets/inventory_stock_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_formula_');
    await HiveService.initForTest(tempDir.path);
  });

  setUp(() async {
    await HiveBoxes.formulaStock.clear();
    await HiveBoxes.inventory.clear();
    await HiveBoxes.feedings.clear();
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

  test('FormulaStock adapter typeId is 21', () {
    expect(FormulaStockAdapter().typeId, 21);
  });

  test('30 ml of milk uses 4.4 g and opens a can when the tin is empty', () {
    final stock = FormulaStock(
      id: 'formula',
      closedCans: 2,
      openCanRemainingGrams: 0,
      gramsPerCan: 800,
      updatedAt: DateTime(2026, 9, 1),
    );
    expect(stock.gramsForPreparedMl(30), closeTo(4.4, 0.001));
    expect(stock.gramsForPreparedMl(150), closeTo(22, 0.001));

    final used = stock.consumePreparedMl(150);
    expect(used.insufficient, isFalse);
    expect(used.stock.closedCans, 1);
    expect(used.stock.openCanRemainingGrams, closeTo(778, 0.001));

    final back = used.stock.restorePreparedMl(150);
    expect(back.closedCans, 2);
    expect(back.openCanRemainingGrams, closeTo(0, 0.001));
  });

  test('consume clamps at 0 and reports insufficient', () {
    final stock = FormulaStock(
      id: 'formula',
      closedCans: 0,
      openCanRemainingGrams: 10,
      gramsPerCan: 800,
      updatedAt: DateTime(2026, 9, 1),
    );
    final used = stock.consumePreparedMl(250);
    expect(used.insufficient, isTrue);
    expect(used.stock.closedCans, 0);
    expect(used.stock.openCanRemainingGrams, closeTo(0, 0.001));
  });

  test('legacy ml-per-can stock migrates to powder grams', () {
    final stock = FormulaStock.fromLegacyMl(
      id: 'formula',
      closedCans: 4,
      remainingMl: 840,
      mlPerCan: 5600,
      updatedAt: DateTime(2026, 9, 1),
    );
    expect(stock.closedCans, 4);
    expect(stock.gramsPerCan, 800);
    expect(stock.scoopGrams, 4.4);
    expect(stock.mlPerScoop, 30);
    expect(stock.openCanRemainingGrams, closeTo(123.2, 0.001));
    expect(stock.approxPreparedMl, 840);
  });

  test('breast formulaMl is 0; bottle uses quantityMl', () {
    final breast = Feeding(
      id: 'b',
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      quantityMl: 120,
      at: DateTime(2026, 9, 1),
    );
    final bottle = Feeding(
      id: 'f',
      kind: FeedingKind.bottle,
      side: BreastSide.none,
      durationSeconds: 600,
      quantityMl: 120,
      at: DateTime(2026, 9, 1),
    );
    expect(breast.formulaMl, 0);
    expect(bottle.formulaMl, 120);
  });

  test('logging a bottle deducts; breast does not; delete restores', () {
    final c = container();
    addTearDown(c.dispose);
    final formula = c.read(formulaStockProvider.notifier);
    formula.setClosedCans(2);
    formula.setOpenRemainingGrams(0);

    c
        .read(feedingListProvider.notifier)
        .add(
          Feeding(
            id: 'breast-1',
            kind: FeedingKind.breast,
            side: BreastSide.left,
            durationSeconds: 600,
            at: DateTime(2026, 9, 1, 10),
          ),
        );
    expect(c.read(formulaStockProvider)!.closedCans, 2);
    expect(
      c.read(formulaStockProvider)!.openCanRemainingGrams,
      closeTo(0, 0.001),
    );

    c
        .read(feedingListProvider.notifier)
        .add(
          Feeding(
            id: 'bot-1',
            kind: FeedingKind.bottle,
            side: BreastSide.none,
            durationSeconds: 300,
            quantityMl: 150,
            at: DateTime(2026, 9, 1, 11),
          ),
        );
    expect(formula.consume(150), isFalse);
    expect(c.read(formulaStockProvider)!.closedCans, 1);
    expect(
      c.read(formulaStockProvider)!.openCanRemainingGrams,
      closeTo(778, 0.001),
    );

    final stored = HiveBoxes.feedings.get('bot-1')!;
    c.read(feedingListProvider.notifier).remove('bot-1');
    formula.restore(stored.formulaMl);
    expect(c.read(formulaStockProvider)!.closedCans, 2);
    expect(
      c.read(formulaStockProvider)!.openCanRemainingGrams,
      closeTo(0, 0.001),
    );
  });

  test('reducing a bottle restores the same powder grams', () {
    final c = container();
    addTearDown(c.dispose);
    final formula = c.read(formulaStockProvider.notifier);
    formula.setClosedCans(0);
    formula.setOpenRemainingGrams(200);
    expect(formula.consume(150), isFalse);
    expect(
      c.read(formulaStockProvider)!.openCanRemainingGrams,
      closeTo(178, 0.001),
    );
    formula.restore(60);
    expect(
      c.read(formulaStockProvider)!.openCanRemainingGrams,
      closeTo(186.8, 0.001),
    );
    expect(c.read(formulaStockProvider)!.closedCans, 0);
  });

  test('consume is no-op when formula stock was never set', () {
    final c = container();
    addTearDown(c.dispose);
    final formula = c.read(formulaStockProvider.notifier);
    expect(formula.consume(120), isFalse);
    expect(c.read(formulaStockProvider), isNull);
  });

  test('adapter persists cans, grams, scoop, and ml per scoop', () {
    final at = DateTime(2026, 9, 1, 10);
    HiveBoxes.formulaStock.put(
      'formula',
      FormulaStock(
        id: 'formula',
        closedCans: 3,
        openCanRemainingGrams: 320,
        gramsPerCan: 800,
        scoopGrams: 4.4,
        mlPerScoop: 30,
        updatedAt: at,
      ),
    );
    final stored = HiveBoxes.formulaStock.get('formula')!;
    expect(stored.closedCans, 3);
    expect(stored.openCanRemainingGrams, closeTo(320, 0.001));
    expect(stored.gramsPerCan, 800);
    expect(stored.scoopGrams, closeTo(4.4, 0.001));
    expect(stored.mlPerScoop, 30);
    expect(stored.approxPreparedMl, 2182);
  });

  test('addPack adds closed cans', () {
    final c = container();
    addTearDown(c.dispose);
    final formula = c.read(formulaStockProvider.notifier);
    formula.addPack(2);
    expect(c.read(formulaStockProvider)!.closedCans, 2);
    formula.addPack(1);
    expect(c.read(formulaStockProvider)!.closedCans, 3);
  });

  test('home bar shows latas or remaining grams', () {
    final l10n = lookupAppLocalizations(const Locale('pt', 'PT'));
    final withCans = FormulaStock(
      id: 'formula',
      closedCans: 4,
      openCanRemainingGrams: 320,
      gramsPerCan: 800,
      updatedAt: DateTime(2026, 9, 1),
    );
    final onlyOpen = FormulaStock(
      id: 'formula',
      closedCans: 0,
      openCanRemainingGrams: 320,
      gramsPerCan: 800,
      updatedAt: DateTime(2026, 9, 1),
    );
    expect(formulaStockBarLabel(withCans, l10n), 'Leite 4 latas');
    expect(formulaStockBarLabel(onlyOpen, l10n), 'Leite 320 g');
    expect(formulaStockBarLabel(null, l10n), isNull);
  });

  testWidgets(
    'Stock screen shows formula rows and Home bar includes leite',
    timeout: const Timeout(Duration(seconds: 20)),
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      await tester.pumpWidget(wrap(const StockScreen()));
      await tester.pump();
      expect(find.text('Latas fechadas'), findsOneWidget);
      expect(find.text('Peso da lata'), findsOneWidget);
      expect(find.text('Lata aberta'), findsOneWidget);
      expect(find.text('Colher'), findsOneWidget);
      expect(find.text('ml por colher'), findsOneWidget);
      expect(find.text('ml por lata'), findsNothing);
      expect(find.text('0.8 kg'), findsOneWidget);
      expect(find.text('0 / 800'), findsOneWidget);
      expect(find.text('4.4 g'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);

      final scope = ProviderScope.containerOf(
        tester.element(find.byType(StockScreen)),
      );
      scope
          .read(inventoryListProvider.notifier)
          .setQuantity(InventoryKind.diaper, 47);
      scope
          .read(inventoryListProvider.notifier)
          .setQuantity(InventoryKind.wipes, 97);
      scope.read(formulaStockProvider.notifier).setClosedCans(2);
      await tester.pump();

      expect(find.text('2'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(wrap(const InventoryStockRow()));
      await tester.pump();
      expect(
        find.text('Fraldas 47  ·  Toalhitas 97  ·  Leite 2 latas'),
        findsOneWidget,
      );
    },
  );
}
