import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/weight_entry.dart';
import '../providers/weight_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class WeightFormScreen extends ConsumerStatefulWidget {
  const WeightFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<WeightFormScreen> createState() => _WeightFormScreenState();
}

class _WeightFormScreenState extends ConsumerState<WeightFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _kgController = TextEditingController();

  WeightSubject _subject = WeightSubject.baby;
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
    WeightEntry? found;
    for (final item in ref.read(weightListProvider)) {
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
    _subject = found.subject;
    _date = startOfLocalDay(found.date);
    _kgController.text = _kgText(found.kg);
  }

  String _kgText(double kg) {
    if (kg == kg.roundToDouble()) {
      return kg.toInt().toString();
    }
    return kg.toString();
  }

  @override
  void dispose() {
    _kgController.dispose();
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
    final raw = _kgController.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) {
      _showError(l10n.errorWeightKg);
      return;
    }
    final kg = double.tryParse(raw);
    if (kg == null || kg <= 0) {
      _showError(l10n.errorWeightKg);
      return;
    }

    final entry = WeightEntry(
      id: _isEditing ? widget.entryId! : '',
      kg: kg,
      subject: _subject,
      date: startOfLocalDay(_date),
    );
    final notifier = ref.read(weightListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final today = startOfLocalDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.weight),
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
            Text(l10n.subject, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.baby,
                  selected: _subject == WeightSubject.baby,
                  onSelected: () =>
                      setState(() => _subject = WeightSubject.baby),
                ),
                _ChoiceChip(
                  label: l10n.mother,
                  selected: _subject == WeightSubject.mother,
                  onSelected: () =>
                      setState(() => _subject = WeightSubject.mother),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.weightKg, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _kgController,
              style: _labelStyle,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                hintText: l10n.hintKg,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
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
                  onSelected: () => setState(() => _date = today),
                ),
                _ChoiceChip(
                  label: l10n.yesterday,
                  selected: isSameLocalDay(_date, yesterday),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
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
