import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/weight_entry.dart';
import '../providers/weight_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/large_action_button.dart';

class WeightFormScreen extends ConsumerStatefulWidget {
  const WeightFormScreen({super.key});

  @override
  ConsumerState<WeightFormScreen> createState() => _WeightFormScreenState();
}

class _WeightFormScreenState extends ConsumerState<WeightFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _kgController = TextEditingController();

  WeightSubject _subject = WeightSubject.baby;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    _date = startOfLocalDay(DateTime.now());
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

    ref
        .read(weightListProvider.notifier)
        .add(WeightEntry(id: '', kg: kg, subject: _subject, date: _date));
    _leave();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    setState(() => _date = startOfLocalDay(date));
  }

  bool _isSameDay(DateTime a, DateTime b) => isSameLocalDay(a, b);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final today = startOfLocalDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.weight)),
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
            Text(l10n.date, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.today,
                  selected: _isSameDay(_date, today),
                  onSelected: () => setState(() => _date = today),
                ),
                _ChoiceChip(
                  label: l10n.yesterday,
                  selected: _isSameDay(_date, yesterday),
                  onSelected: () => setState(() => _date = yesterday),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(56, 56),
                ),
                onPressed: _pickDate,
                child: Text(dateFormat.format(_date), style: _labelStyle),
              ),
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
