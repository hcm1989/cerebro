import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/water_entry.dart';
import '../providers/water_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class WaterFormScreen extends ConsumerStatefulWidget {
  const WaterFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<WaterFormScreen> createState() => _WaterFormScreenState();
}

class _WaterFormScreenState extends ConsumerState<WaterFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);
  static const _quickAmounts = [50, 100, 150, 200];

  final _mlController = TextEditingController();

  DateTime _at = DateTime.now();
  bool _missingEntry = false;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    if (!_isEditing) return;
    final id = widget.entryId!;
    WaterEntry? found;
    for (final item in ref.read(waterListProvider)) {
      if (item.id == id) {
        found = item;
        break;
      }
    }
    if (found == null) {
      _missingEntry = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _leave();
      });
      return;
    }
    _at = found.at;
    _mlController.text = '${found.ml}';
  }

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
    if (_isEditing) {
      ref.read(waterListProvider.notifier).update(
        WaterEntry(id: widget.entryId!, ml: ml, at: _at),
      );
      _leave();
    } else {
      _saveMl(ml);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.water),
        actions: [
          TextButton(
            onPressed: _leave,
            child: Text(l10n.cancel),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!_isEditing) ...[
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
            ],
            Text(
              _isEditing ? l10n.amountMl : l10n.customAmountMl,
              style: _labelStyle,
            ),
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
            if (_isEditing) ...[
              const SizedBox(height: 24),
              DateTimePickerField(
                label: l10n.dateAndTime,
                value: _at,
                onChanged: (value) => setState(() => _at = value),
              ),
            ],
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
