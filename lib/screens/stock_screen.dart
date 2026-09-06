import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/compact_ui.dart';
import '../widgets/empty_state.dart';

class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(inventoryListProvider);
    InventoryItem? diapers;
    InventoryItem? wipes;
    for (final item in items) {
      if (item.kind == InventoryKind.diaper) diapers = item;
      if (item.kind == InventoryKind.wipes) wipes = item;
    }
    final anyDefined = diapers != null || wipes != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stock)),
      body: anyDefined
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _StockCard(
                  key: const ValueKey(InventoryKind.diaper),
                  kind: InventoryKind.diaper,
                  item: diapers,
                  title: l10n.diapersStock,
                  icon: Icons.baby_changing_station,
                ),
                const SizedBox(height: 12),
                _StockCard(
                  key: const ValueKey(InventoryKind.wipes),
                  kind: InventoryKind.wipes,
                  item: wipes,
                  title: l10n.wipesStock,
                  icon: Icons.cleaning_services_outlined,
                ),
              ],
            )
          : EmptyState(
              icon: Icons.inventory_2_outlined,
              message: l10n.stockEmpty,
              action: FilledButton(
                onPressed: () => _setInitial(context, ref),
                child: Text(l10n.setStock),
              ),
            ),
    );
  }
}

class _StockCard extends ConsumerWidget {
  const _StockCard({
    super.key,
    required this.kind,
    required this.item,
    required this.title,
    required this.icon,
  });

  final InventoryKind kind;
  final InventoryItem? item;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final defined = item != null;

    return DecoratedBox(
      decoration: compactTileDecoration(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: compactAccent(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              defined ? '${item!.quantity}' : '—',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: dark
                    ? AppColors.accent
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
            if (defined && item!.label.isNotEmpty)
              Text(item!.label, style: TextStyle(fontSize: 13, color: muted)),
            if (defined && item!.isLow)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.stockLow,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ),
            const SizedBox(height: 12),
            if (!defined)
              SizedBox(
                width: double.infinity,
                height: tapSize,
                child: OutlinedButton(
                  onPressed: () => _promptAdjust(context, ref, kind, item),
                  child: Text(l10n.setStock),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: tapSize,
                      child: FilledButton(
                        onPressed: () => _promptPack(context, ref, kind),
                        child: Text(l10n.addPack),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: tapSize,
                      child: OutlinedButton(
                        onPressed: () =>
                            _promptAdjust(context, ref, kind, item),
                        child: Text(l10n.adjustStock),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _setInitial(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final notifier = ref.read(inventoryListProvider.notifier);
  final diapers = TextEditingController();
  final wipes = TextEditingController();
  final opened = await _openDialog<bool>(
    context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.setStock),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: diapers,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.diapersStock),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: wipes,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.wipesStock),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.save),
          ),
        ],
      );
    },
  );
  final d = int.tryParse(diapers.text.trim());
  final w = int.tryParse(wipes.text.trim());
  final saved = opened.value == true;
  _afterRouteGone(opened.route, () {
    diapers.dispose();
    wipes.dispose();
    if (!saved) return;
    if (d != null) notifier.setQuantity(InventoryKind.diaper, d);
    if (w != null) notifier.setQuantity(InventoryKind.wipes, w);
  });
  if (!context.mounted) return;
}

Future<void> _promptPack(
  BuildContext context,
  WidgetRef ref,
  InventoryKind kind,
) async {
  final l10n = AppLocalizations.of(context);
  final notifier = ref.read(inventoryListProvider.notifier);
  final hint = kind == InventoryKind.diaper ? '42' : '80';
  final prompted = await _promptNumber(
    context,
    title: l10n.addPack,
    label: l10n.packAmount,
    hint: hint,
  );
  final amount = prompted.value;
  if (amount == null || amount <= 0) return;
  _afterRouteGone(prompted.route, () {
    notifier.addPack(kind, amount);
  });
  if (!context.mounted) return;
}

Future<void> _promptAdjust(
  BuildContext context,
  WidgetRef ref,
  InventoryKind kind,
  InventoryItem? item,
) async {
  final l10n = AppLocalizations.of(context);
  final notifier = ref.read(inventoryListProvider.notifier);
  final prompted = await _promptNumber(
    context,
    title: item == null ? l10n.setStock : l10n.adjustStock,
    label: l10n.initialStock,
    hint: item?.quantity.toString() ?? '0',
    initial: item?.quantity.toString(),
  );
  final amount = prompted.value;
  if (amount == null || amount < 0) return;
  _afterRouteGone(prompted.route, () {
    notifier.setQuantity(kind, amount);
  });
  if (!context.mounted) return;
}

Future<_DialogPop<int>> _promptNumber(
  BuildContext context, {
  required String title,
  required String label,
  required String hint,
  String? initial,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial ?? '');
  final opened = await _openDialog<int>(
    context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: label, hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(
                int.tryParse(controller.text.trim()),
              );
            },
            child: Text(l10n.save),
          ),
        ],
      );
    },
  );
  _afterRouteGone(opened.route, controller.dispose);
  return opened;
}

class _DialogPop<T> {
  const _DialogPop(this.value, this.route);

  final T? value;
  final DialogRoute<T> route;
}

/// Pushes a dialog and returns on pop (single [Navigator.pop]).
///
/// Do not refresh [inventoryListProvider] until [_afterRouteGone] — the
/// overlay can still depend on [ProviderScope] between pop and dispose.
Future<_DialogPop<T>> _openDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<T>(
    context: context,
    builder: builder,
    themes: InheritedTheme.capture(
      from: context,
      to: navigator.context,
    ),
  );
  final value = await navigator.push<T>(route);
  return _DialogPop<T>(value, route);
}

/// Runs [action] after [route] is disposed and one more frame has passed.
void _afterRouteGone<T>(TransitionRoute<T> route, VoidCallback action) {
  route.completed.then((_) {
    WidgetsBinding.instance.addPostFrameCallback((_) => action());
  });
}
