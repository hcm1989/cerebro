import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/medication.dart';
import '../providers/medication_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/medication_reminder.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MedicationFormScreen extends ConsumerStatefulWidget {
  const MedicationFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState extends ConsumerState<MedicationFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();

  DoseUnit _unit = DoseUnit.ml;
  DateTime _at = DateTime.now();
  DateTime? _nextDoseAt;
  bool _reminderEnabled = false;
  late int _reminderMinutes;
  bool _missingEntry = false;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _reminderMinutes = reminderMinutesFromClock(_at.hour, _at.minute);
    if (!_isEditing) return;
    final id = widget.entryId!;
    Medication? found;
    for (final item in ref.read(medicationListProvider)) {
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
    _doseController.text = _decimalText(found.dose);
    _unit = found.unit;
    _reasonController.text = found.reason;
    _at = found.at;
    _nextDoseAt = found.nextDoseAt;
    _notesController.text = found.notes;
    _reminderEnabled = found.reminderEnabled;
    _reminderMinutes =
        found.reminderMinutes ??
        reminderMinutesFromClock(found.at.hour, found.at.minute);
  }

  String _decimalText(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _reasonController.dispose();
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

  Future<void> _toggleReminder(bool enabled) async {
    if (!enabled) {
      setState(() => _reminderEnabled = false);
      return;
    }
    var granted = false;
    try {
      granted = await ref.read(notificationServiceProvider).requestPermission();
    } catch (_) {
      granted = false;
    }
    if (!mounted) return;
    if (!granted) {
      setState(() => _reminderEnabled = false);
      _showError(AppLocalizations.of(context).notificationPermissionDenied);
      return;
    }
    setState(() => _reminderEnabled = true);
  }

  Future<void> _pickReminderTime() async {
    final clock = reminderClock(_reminderMinutes);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: clock.hour, minute: clock.minute),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _reminderMinutes = reminderMinutesFromClock(picked.hour, picked.minute);
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError(AppLocalizations.of(context).errorMedicationName);
      return;
    }

    final doseRaw = _doseController.text.trim().replaceAll(',', '.');
    final dose = double.tryParse(doseRaw);
    if (dose == null || dose <= 0) {
      _showError(AppLocalizations.of(context).errorDose);
      return;
    }

    final medication = Medication(
      id: _isEditing ? widget.entryId! : '',
      name: name,
      dose: dose,
      unit: _unit,
      reason: _reasonController.text.trim(),
      at: _at,
      nextDoseAt: _nextDoseAt,
      notes: _notesController.text.trim(),
      reminderEnabled: _reminderEnabled,
      reminderMinutes: _reminderEnabled ? _reminderMinutes : null,
      repeatDaily: _reminderEnabled,
    );
    final notifier = ref.read(medicationListProvider.notifier);
    if (_isEditing) {
      notifier.update(medication);
    } else {
      notifier.add(medication);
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
    ref.read(medicationListProvider.notifier).remove(widget.entryId!);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.medication),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: l10n.delete,
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete),
            ),
          TextButton(onPressed: _leave, child: Text(l10n.cancel)),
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
            const SizedBox(height: 24),
            Text(l10n.dose, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _doseController,
              style: _labelStyle,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelStyle: _labelStyle,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.unit, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.unitMl,
                  selected: _unit == DoseUnit.ml,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _unit = DoseUnit.ml),
                ),
                _ChoiceChip(
                  label: l10n.unitMg,
                  selected: _unit == DoseUnit.mg,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _unit = DoseUnit.mg),
                ),
                _ChoiceChip(
                  label: l10n.unitDrops,
                  selected: _unit == DoseUnit.drops,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _unit = DoseUnit.drops),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.reason, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              style: _labelStyle,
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
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.dateAndTime,
              value: _at,
              onChanged: (value) => setState(() => _at = value),
            ),
            const SizedBox(height: 24),
            if (_nextDoseAt == null)
              SizedBox(
                width: double.infinity,
                height: chipMin,
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _nextDoseAt = DateTime.now().add(const Duration(hours: 4));
                  }),
                  child: Text(l10n.setNextDose),
                ),
              )
            else ...[
              DateTimePickerField(
                label: l10n.nextDoseOptional,
                value: _nextDoseAt!,
                futureDays: 30,
                onChanged: (value) => setState(() => _nextDoseAt = value),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: chipMin,
                child: OutlinedButton(
                  onPressed: () => setState(() => _nextDoseAt = null),
                  child: Text(l10n.clearNextDose),
                ),
              ),
            ],
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: chipMin),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reminderOn, style: _labelStyle),
                value: _reminderEnabled,
                onChanged: _toggleReminder,
              ),
            ),
            if (_reminderEnabled) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: chipMin),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderTime, style: _labelStyle),
                  trailing: Text(
                    TimeOfDay(
                      hour: reminderClock(_reminderMinutes).hour,
                      minute: reminderClock(_reminderMinutes).minute,
                    ).format(context),
                    style: _labelStyle,
                  ),
                  onTap: _pickReminderTime,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.reminderDailyHint,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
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
