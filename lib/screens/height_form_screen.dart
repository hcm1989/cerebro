import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/height_entry.dart';
import '../providers/height_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class HeightFormScreen extends ConsumerStatefulWidget {
  const HeightFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<HeightFormScreen> createState() => _HeightFormScreenState();
}

class _HeightFormScreenState extends ConsumerState<HeightFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _cmController = TextEditingController();

  DateTime _date = startOfLocalDay(DateTime.now());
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
    HeightEntry? found;
    for (final item in ref.read(heightListProvider)) {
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
    _date = startOfLocalDay(found.date);
    _cmController.text = _decimalText(found.cm);
  }

  String _decimalText(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  void dispose() {
    _cmController.dispose();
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

  void _save() {
    final l10n = AppLocalizations.of(context);
    final raw = _cmController.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) {
      _showError(l10n.errorHeight);
      return;
    }
    final cm = double.tryParse(raw);
    if (cm == null || cm <= 0) {
      _showError(l10n.errorHeight);
      return;
    }

    final entry = HeightEntry(
      id: _isEditing ? widget.entryId! : '',
      cm: cm,
      date: startOfLocalDay(_date),
    );
    final notifier = ref.read(heightListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
    }
    _leave();
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.confirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    ref.read(heightListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final chipMin = night ? 64.0 : 56.0;
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final today = startOfLocalDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.height),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.delete,
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete),
            ),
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
            Text(l10n.heightCm, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _cmController,
              style: _labelStyle,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                hintText: 'cm',
                labelStyle: _labelStyle,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.date,
              value: _date,
              dateOnly: true,
              onChanged: (value) =>
                  setState(() => _date = startOfLocalDay(value)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.today,
                  selected: isSameLocalDay(_date, today),
                  minHeight: chipMin,
                  onSelected: () => setState(() => _date = today),
                ),
                _ChoiceChip(
                  label: l10n.yesterday,
                  selected: isSameLocalDay(_date, yesterday),
                  minHeight: chipMin,
                  onSelected: () => setState(() => _date = yesterday),
                ),
              ],
            ),
            const SizedBox(height: 32),
            LargeActionButton(
              icon: Icons.check,
              label: l10n.save,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.minHeight = 56,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: FilterChip(
        showCheckmark: false,
        label: Text(label, style: const TextStyle(fontSize: 18)),
        selected: selected,
        onSelected: (value) {
          if (value) onSelected();
        },
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}


