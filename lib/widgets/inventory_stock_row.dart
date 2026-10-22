import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/formula_stock.dart';
import '../models/inventory_item.dart';
import '../providers/formula_stock_provider.dart';
import '../providers/inventory_provider.dart';
import '../theme/app_colors.dart';
import 'compact_ui.dart';

String? formulaStockBarLabel(FormulaStock? stock, AppLocalizations l10n) {
  if (stock == null || !stock.hasStock) return null;
  if (stock.closedCans > 0) {
    return '${l10n.milkStock} ${l10n.milkStockCans(stock.closedCans)}';
  }
  final grams = FormulaStock.formatGramsAmount(stock.openCanRemainingGrams);
  return '${l10n.milkStock} $grams g';
}

class InventoryStockRow extends ConsumerWidget {
  const InventoryStockRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    final items = ref.watch(inventoryListProvider);
    InventoryItem? diapers;
    InventoryItem? wipes;
    for (final item in items) {
      if (item.kind == InventoryKind.diaper) diapers = item;
      if (item.kind == InventoryKind.wipes) wipes = item;
    }
    final formulaLabel = formulaStockBarLabel(
      ref.watch(formulaStockProvider),
      l10n,
    );
    final parts = [
      if (diapers != null) '${l10n.diapersStock} ${diapers.quantity}',
      if (wipes != null) '${l10n.wipesStock} ${wipes.quantity}',
      ?formulaLabel,
    ];
    final anyDefined = parts.isNotEmpty;
    final low = (diapers?.isLow ?? false) || (wipes?.isLow ?? false);
    final muted = dark ? AppColors.muted : AppColors.lightMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/stock'),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: compactTileDecoration(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      anyDefined
                          ? parts.join('  ·  ')
                          : '${l10n.stock} · ${l10n.stockEmpty}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 0.15,
                        fontWeight: FontWeight.w600,
                        color: low
                            ? (dark
                                  ? compactAccent(context)
                                  : AppColors.lightNavSelected)
                            : (dark
                                  ? AppColors.onSurface
                                  : AppColors.lightText),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
