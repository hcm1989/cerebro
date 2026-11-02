import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/creche_provider.dart';
import '../theme/app_colors.dart';
import 'compact_ui.dart';

class CrecheStockLine extends ConsumerWidget {
  const CrecheStockLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(crecheStockProvider);
    if (stock.diapers <= 0 && stock.wipes <= 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final muted = isDarkSurface(context) ? AppColors.muted : AppColors.lightMuted;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            foregroundColor: muted,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => context.push('/creche'),
          child: Text(
            l10n.crecheHomeLine(stock.diapers, stock.wipes),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ),
      ),
    );
  }
}
