import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/formula_stock.dart';
import '../models/inventory_item.dart';
import '../providers/formula_stock_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/wipes_defaults_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/compact_ui.dart';

enum _PackKind { diaper, wipes, formula }

class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  _PackKind? _packKind;
  int _packQty = 42;

  void _leavePack() {
    setState(() => _packKind = null);
  }

  void _openPack(_PackKind kind) {
    setState(() {
      _packKind = kind;
      _packQty = switch (kind) {
        _PackKind.diaper => 42,
        _PackKind.wipes => 80,
        _PackKind.formula => 1,
      };
    });
  }

  void _savePack() {
    final kind = _packKind;
    if (kind == null || _packQty <= 0) return;
    if (kind == _PackKind.formula) {
      ref.read(formulaStockProvider.notifier).addPack(_packQty);
      _leavePack();
      return;
    }
    final inventoryKind = kind == _PackKind.diaper
        ? InventoryKind.diaper
        : InventoryKind.wipes;
    final notifier = ref.read(inventoryListProvider.notifier);
    final existing = notifier.itemFor(inventoryKind);
    if (existing == null) {
      notifier.setQuantity(inventoryKind, _packQty);
    } else {
      notifier.addPack(inventoryKind, _packQty);
    }
    _leavePack();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_packKind != null) {
      return CompactRecordScaffold(
        title: l10n.addPack,
        cancelLabel: l10n.cancel,
        onCancel: _leavePack,
        saveLabel: l10n.save,
        onSave: _savePack,
        children: [
          CompactStepperRow(
            label: '$_packQty',
            onMinus: _packQty > 1 ? () => setState(() => _packQty -= 1) : null,
            onMinusLongPress: _packQty > 5
                ? () => setState(() => _packQty -= 5)
                : null,
            onPlus: () => setState(() => _packQty += 1),
            onPlusLongPress: () => setState(() => _packQty += 5),
          ),
        ],
      );
    }

    final items = ref.watch(inventoryListProvider);
    InventoryItem? diapers;
    InventoryItem? wipes;
    for (final item in items) {
      if (item.kind == InventoryKind.diaper) diapers = item;
      if (item.kind == InventoryKind.wipes) wipes = item;
    }

    final shared = ref.watch(stockSharedProvider);

    return CompactPageScaffold(
      title: l10n.stock,
      children: [
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          minTileHeight: 48,
          title: Text(
            l10n.stockShared,
            style: const TextStyle(
              fontSize: 15,
              letterSpacing: 0.15,
              fontWeight: FontWeight.w600,
            ),
          ),
          value: shared,
          onChanged: (value) {
            ref.read(stockSharedProvider.notifier).setShared(value);
          },
        ),
        const SizedBox(height: 8),
        _StockRow(
          kind: InventoryKind.diaper,
          item: diapers,
          title: l10n.diapersStock,
          icon: Icons.baby_changing_station,
          onUse: diapers == null || diapers.quantity <= 0
              ? null
              : () => ref
                    .read(inventoryListProvider.notifier)
                    .consume(InventoryKind.diaper),
          onPack: () => _openPack(_PackKind.diaper),
          useLabel: l10n.useStock,
          packLabel: l10n.addPack,
          lowLabel: l10n.stockLow,
        ),
        const SizedBox(height: 8),
        _StockRow(
          kind: InventoryKind.wipes,
          item: wipes,
          title: l10n.wipesStock,
          icon: Icons.cleaning_services_outlined,
          onUse: wipes == null || wipes.quantity <= 0
              ? null
              : () => ref
                    .read(inventoryListProvider.notifier)
                    .consume(InventoryKind.wipes),
          onPack: () => _openPack(_PackKind.wipes),
          useLabel: l10n.useStock,
          packLabel: l10n.addPack,
          lowLabel: l10n.stockLow,
        ),
        const SizedBox(height: 8),
        _FormulaStockCard(onPack: () => _openPack(_PackKind.formula)),
        const SizedBox(height: 16),
        Text(
          l10n.wipesPerChange,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.15,
            color: isDarkSurface(context)
                ? AppColors.onSurface
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        _WipesDefaultRow(label: l10n.wet, kind: DiaperKind.wet),
        const SizedBox(height: 6),
        _WipesDefaultRow(label: l10n.dirty, kind: DiaperKind.dirty),
        const SizedBox(height: 6),
        _WipesDefaultRow(label: l10n.both, kind: DiaperKind.both),
      ],
    );
  }
}

class _FormulaStockCard extends ConsumerWidget {
  const _FormulaStockCard({required this.onPack});

  final VoidCallback onPack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stock = ref.watch(formulaStockProvider);
    final closed = stock?.closedCans ?? 0;
    final remaining = stock?.openCanRemainingGrams ?? 0;
    final perCan =
        stock?.effectiveGramsPerCan ?? FormulaStock.defaultGramsPerCan;
    final scoop = stock?.effectiveScoopGrams ?? FormulaStock.defaultScoopGrams;
    final mlPerScoop =
        stock?.effectiveMlPerScoop ?? FormulaStock.defaultMlPerScoop;
    final notifier = ref.read(formulaStockProvider.notifier);
    final muted = isDarkSurface(context)
        ? AppColors.muted
        : AppColors.lightMuted;
    final canAddOpen = perCan - remaining >= 0.05;
    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_drink_outlined,
                  color: compactAccent(context),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.milkStock,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _FormulaStepperRow(
              label: l10n.closedCans,
              value: '$closed',
              onMinus: closed > 0
                  ? () => notifier.setClosedCans(closed - 1)
                  : null,
              onMinusLongPress: closed > 5
                  ? () => notifier.setClosedCans(closed - 5)
                  : null,
              onPlus: () => notifier.setClosedCans(closed + 1),
              onPlusLongPress: () => notifier.setClosedCans(closed + 5),
            ),
            const SizedBox(height: 6),
            _FormulaStepperRow(
              label: l10n.canWeight,
              value: FormulaStock.formatCanKg(perCan),
              onMinus: perCan > FormulaStock.minGramsPerCan
                  ? () => notifier.setGramsPerCan(perCan - 100)
                  : null,
              onMinusLongPress: perCan > FormulaStock.minGramsPerCan
                  ? () => notifier.setGramsPerCan(perCan - 500)
                  : null,
              onPlus: perCan < FormulaStock.maxGramsPerCan
                  ? () => notifier.setGramsPerCan(perCan + 100)
                  : null,
              onPlusLongPress: perCan < FormulaStock.maxGramsPerCan
                  ? () => notifier.setGramsPerCan(perCan + 500)
                  : null,
            ),
            const SizedBox(height: 6),
            _FormulaStepperRow(
              label: l10n.openCan,
              value: '${FormulaStock.formatGramsAmount(remaining)} / $perCan',
              onMinus: remaining > 0
                  ? () => notifier.setOpenRemainingGrams(remaining - 10)
                  : null,
              onMinusLongPress: remaining > 0
                  ? () => notifier.setOpenRemainingGrams(remaining - 100)
                  : null,
              onPlus: canAddOpen
                  ? () => notifier.setOpenRemainingGrams(remaining + 10)
                  : null,
              onPlusLongPress: canAddOpen
                  ? () => notifier.setOpenRemainingGrams(remaining + 100)
                  : null,
            ),
            if (remaining >= 0.05) ...[
              const SizedBox(height: 4),
              Text(
                l10n.approxPreparedMl(stock?.approxPreparedMl ?? 0),
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 0.1,
                  color: muted,
                ),
              ),
            ],
            const SizedBox(height: 6),
            _FormulaStepperRow(
              label: l10n.scoop,
              value: '${FormulaStock.formatGramsAmount(scoop)} g',
              onMinus: scoop > 0.1
                  ? () => notifier.setScoopGrams(scoop - 0.1)
                  : null,
              onMinusLongPress: scoop > 0.1
                  ? () => notifier.setScoopGrams(scoop - 0.5)
                  : null,
              onPlus: scoop < 30
                  ? () => notifier.setScoopGrams(scoop + 0.1)
                  : null,
              onPlusLongPress: scoop < 30
                  ? () => notifier.setScoopGrams(scoop + 0.5)
                  : null,
            ),
            const SizedBox(height: 6),
            _FormulaStepperRow(
              label: l10n.mlPerScoop,
              value: '$mlPerScoop',
              onMinus: mlPerScoop > 1
                  ? () => notifier.setMlPerScoop(mlPerScoop - 1)
                  : null,
              onMinusLongPress: mlPerScoop > 1
                  ? () => notifier.setMlPerScoop(mlPerScoop - 5)
                  : null,
              onPlus: mlPerScoop < 300
                  ? () => notifier.setMlPerScoop(mlPerScoop + 1)
                  : null,
              onPlusLongPress: mlPerScoop < 300
                  ? () => notifier.setMlPerScoop(mlPerScoop + 5)
                  : null,
            ),
            const SizedBox(height: 8),
            CompactChoiceChip(
              label: l10n.addPack,
              selected: false,
              fillWidth: true,
              onSelected: onPack,
            ),
          ],
        ),
      ),
    );
  }
}

class _FormulaStepperRow extends StatelessWidget {
  const _FormulaStepperRow({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.onMinusLongPress,
    this.onPlusLongPress,
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback? onMinusLongPress;
  final VoidCallback? onPlusLongPress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              letterSpacing: 0.15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CircleStepButton(
          icon: Icons.remove,
          onPressed: onMinus,
          onLongPress: onMinusLongPress,
        ),
        SizedBox(
          width: 88,
          child: Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
        CircleStepButton(
          icon: Icons.add,
          onPressed: onPlus,
          onLongPress: onPlusLongPress,
        ),
      ],
    );
  }
}

class _WipesDefaultRow extends ConsumerWidget {
  const _WipesDefaultRow({required this.label, required this.kind});

  final String label;
  final DiaperKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final defaults = ref.watch(wipesDefaultsProvider);
    final value = defaults.forKind(kind);
    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  letterSpacing: 0.15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            CircleStepButton(
              icon: Icons.remove,
              onPressed: value > 0
                  ? () => ref
                        .read(wipesDefaultsProvider.notifier)
                        .setForKind(kind, value - 1)
                  : null,
            ),
            SizedBox(
              width: 36,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            CircleStepButton(
              icon: Icons.add,
              onPressed: () => ref
                  .read(wipesDefaultsProvider.notifier)
                  .setForKind(kind, value + 1),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.kind,
    required this.item,
    required this.title,
    required this.icon,
    required this.onUse,
    required this.onPack,
    required this.useLabel,
    required this.packLabel,
    required this.lowLabel,
  });

  final InventoryKind kind;
  final InventoryItem? item;
  final String title;
  final IconData icon;
  final VoidCallback? onUse;
  final VoidCallback onPack;
  final String useLabel;
  final String packLabel;
  final String lowLabel;

  @override
  Widget build(BuildContext context) {
    final qty = item?.quantity;
    final low = item?.isLow ?? false;
    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: compactAccent(context), size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                    ),
                  ),
                ),
                Text(
                  qty == null ? '—' : '$qty',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: compactAccent(context),
                  ),
                ),
              ],
            ),
            if (low)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  lowLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            CompactEqualChips(
              children: [
                CompactChoiceChip(
                  label: useLabel,
                  selected: false,
                  fillWidth: true,
                  onSelected: onUse ?? () {},
                ),
                CompactChoiceChip(
                  label: packLabel,
                  selected: false,
                  fillWidth: true,
                  onSelected: onPack,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
