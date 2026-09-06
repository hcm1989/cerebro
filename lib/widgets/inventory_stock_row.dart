import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../theme/app_colors.dart';
import 'compact_ui.dart';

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
    final anyDefined = diapers != null || wipes != null;
    final low = (diapers?.isLow ?? false) || (wipes?.isLow ?? false);
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/stock'),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: compactTileDecoration(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 20,
                    color: compactAccent(context),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: anyDefined
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                [
                                  if (diapers != null)
                                    '${l10n.diapersStock}: ${diapers.quantity}',
                                  if (wipes != null)
                                    '${l10n.wipesStock}: ${wipes.quantity}',
                                ].join('   '),
                                style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: 0.15,
                                  fontWeight: FontWeight.w600,
                                  color: dark
                                      ? AppColors.onSurface
                                      : Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                              if (low)
                                Text(
                                  l10n.stockLow,
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: 0.15,
                                    color: muted,
                                  ),
                                ),
                            ],
                          )
                        : Text(
                            '${l10n.stock} · ${l10n.stockEmpty}',
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 0.15,
                              color: muted,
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
