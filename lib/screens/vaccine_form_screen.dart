import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/vaccine.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/vaccine_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

const _suggestedNames = [
  'hexavalente',
  'meningococo',
  'pneumococo',
  'sarampo',
  'extra',
];

class VaccineFormScreen extends ConsumerStatefulWidget {
  const VaccineFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<VaccineFormScreen> createState() => _VaccineFormScreenState();
}

class _VaccineFormScreenState extends ConsumerState<VaccineFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _scheduledDate = startOfLocalDay(DateTime.now());
  DateTime? _givenDate;
  bool _reminderOn = true;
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
    Vaccine? found;
    for (final item in ref.read(vaccineListProvider)) {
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
    _nameController.text = found.name;
    _scheduledDate = startOfLocalDay(found.scheduledDate);
    _givenDate = found.givenDate;
    _notesController.text = found.notes;
    _reminderOn = found.reminderOn;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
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

  Vaccine _buildEntry() {
    return Vaccine(
      id: _isEditing ? widget.entryId! : '',
      name: _nameController.text.trim(),
      scheduledDate: startOfLocalDay(_scheduledDate),
      givenDate: _givenDate,
      notes: _notesController.text.trim(),
      reminderOn: _reminderOn,
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError(AppLocalizations.of(context).errorVaccineName);
      return;
    }
    final notifier = ref.read(vaccineListProvider.notifier);
    final vaccine = _buildEntry();
    if (_isEditing) {
      notifier.update(vaccine);
    } else {
      notifier.add(vaccine);
    }
    _leave();
  }

  void _markGiven() {
    final now = DateTime.now();
    setState(() => _givenDate = now);
    if (!_isEditing) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    ref.read(vaccineListProvider.notifier).update(
      _buildEntry().copyWith(givenDate: now),
    );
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
    ref.read(vaccineListProvider.notifier).remove(widget.entryId!);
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
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.vaccines),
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
            Text(l10n.medicationName, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: _labelStyle,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelStyle: _labelStyle,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final name in _suggestedNames)
                  _ChoiceChip(
                    label: name,
                    selected: _nameController.text.trim() == name,
                    minHeight: chipMin,
                    onSelected: () => setState(() {
                      _nameController.text = name;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.scheduled,
              value: _scheduledDate,
              dateOnly: true,
              futureDays: 365 * 5,
              onChanged: (value) =>
                  setState(() => _scheduledDate = startOfLocalDay(value)),
            ),
            const SizedBox(height: 24),
            Text(l10n.notes, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              style: _labelStyle,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.optional,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: chipMin),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reminderOn, style: _labelStyle),
                value: _reminderOn,
                onChanged: (value) => setState(() => _reminderOn = value),
              ),
            ),
            if (_givenDate != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.givenOn(DateFormat.yMMMd(locale).format(_givenDate!)),
                style: _labelStyle,
              ),
            ],
            if (_givenDate == null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: chipMin,
                child: OutlinedButton(
                  onPressed: _markGiven,
                  child: Text(l10n.markGiven),
                ),
              ),
            ],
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
