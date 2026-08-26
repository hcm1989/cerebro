import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/water_entry.dart';
import '../providers/water_provider.dart';
import '../widgets/large_action_button.dart';

class WaterFormScreen extends ConsumerStatefulWidget {
  const WaterFormScreen({super.key});

  @override
  ConsumerState<WaterFormScreen> createState() => _WaterFormScreenState();
}

class _WaterFormScreenState extends ConsumerState<WaterFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);
  static const _quickAmounts = [50, 100, 150, 200];

  final _mlController = TextEditingController();

  @override
  void dispose() {
    _mlController.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _saveMl(int ml) {
    if (ml <= 0) {
      _showError(AppLocalizations.of(context).errorAmountMl);
      return;
    }
    ref
        .read(waterListProvider.notifier)
        .add(WaterEntry(id: '', ml: ml, at: DateTime.now()));
    _leave();
  }

  void _saveCustom() {
    final text = _mlController.text.trim();
    final ml = int.tryParse(text);
    if (ml == null || ml <= 0) {
      _showError(AppLocalizations.of(context).errorAmountMl);
      return;
    }
    _saveMl(ml);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.water)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.quickAdd, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final ml in _quickAmounts)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: FilterChip(
                      showCheckmark: false,
                      label: Text(l10n.milliliters(ml), style: _labelStyle),
                      selected: false,
                      onSelected: (_) => _saveMl(ml),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      labelPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.customAmountMl, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _mlController,
              style: _labelStyle,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: l10n.hintMl,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            LargeActionButton(
              icon: Icons.check,
              label: l10n.save,
              onPressed: _saveCustom,
            ),
          ],
        ),
      ),
    );
  }
}
