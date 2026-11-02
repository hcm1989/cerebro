import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/medication.dart';
import '../providers/medication_provider.dart';
import '../providers/notification_provider.dart';
import '../utils/medication_reminder.dart';
import '../widgets/compact_health_type_bar.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class MedicationFormScreen extends ConsumerStatefulWidget {
  const MedicationFormScreen({
    super.key,
    this.entryId,
    this.fromCreche = false,
  });

  final String? entryId;
  final bool fromCreche;

  @override
  ConsumerState<MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState extends ConsumerState<MedicationFormScreen> {
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  DoseUnit _unit = DoseUnit.ml;
  DateTime _at = DateTime.now();
  DateTime? _nextDoseAt;
  String _reason = '';
  bool _reminderEnabled = false;
  late int _reminderMinutes;
  bool _missingEntry = false;
  bool _saving = false;
  String _babyId = '';
  late final CrecheStamp _creche;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _creche = CrecheStamp(requested: widget.fromCreche);
    _creche.load(ref, widget.entryId);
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
    _babyId = found.babyId;
    _nameController.text = found.name;
    _doseController.text = _decimalText(found.dose);
    _unit = found.unit;
    _at = found.at;
    _nextDoseAt = found.nextDoseAt;
    _reason = found.reason;
    _notesController.text = found.notes;
    _reminderEnabled = found.reminderEnabled;
    _reminderMinutes = found.reminderMinutes ??
        reminderMinutesFromClock(found.at.hour, found.at.minute);
  }

  String _decimalText(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    _creche.dispose();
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

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    try {
      await _saveBody();
    } finally {
      _saving = false;
    }
  }

  Future<void> _saveBody() async {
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
    final id = _creche.bindId(_isEditing ? widget.entryId! : '');
    final medication = Medication(
      id: id,
      name: name,
      dose: dose,
      unit: _unit,
      reason: _reason,
      at: _at,
      nextDoseAt: _nextDoseAt,
      notes: _notesController.text.trim(),
      reminderEnabled: _reminderEnabled,
      reminderMinutes: _reminderEnabled ? _reminderMinutes : null,
      repeatDaily: _reminderEnabled,
      babyId: _babyId,
    );
    final allowed = await allowEventOutsideSleep(
      context: context,
      ref: ref,
      at: medication.at,
      babyId: _babyId,
    );
    if (!allowed || !mounted) return;
    final notifier = ref.read(medicationListProvider.notifier);
    if (_isEditing) {
      notifier.update(medication);
    } else {
      notifier.add(medication);
    }
    _creche.persist(ref, id, babyId: _babyId);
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
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.medication,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      extraActions: [
        if (_isEditing)
          IconButton(
            tooltip: l10n.delete,
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      children: [
        if (_creche.active)
          CrecheOriginFields(
            mood: _creche.mood,
            activity: _creche.activity,
            onMood: (mood) => setState(() => _creche.mood = mood),
          ),
        if (!_isEditing) ...[
          const CompactHealthTypeBar(selected: CompactHealthKind.medication),
          const SizedBox(height: 10),
        ],
        CompactField(
          controller: _nameController,
          hint: l10n.medicationName,
        ),
        const SizedBox(height: 8),
        CompactField(
          controller: _doseController,
          hint: l10n.dose,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
        ),
        const SizedBox(height: 8),
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.unitMl,
              selected: _unit == DoseUnit.ml,
              fillWidth: true,
              onSelected: () => setState(() => _unit = DoseUnit.ml),
            ),
            CompactChoiceChip(
              label: l10n.unitMg,
              selected: _unit == DoseUnit.mg,
              fillWidth: true,
              onSelected: () => setState(() => _unit = DoseUnit.mg),
            ),
            CompactChoiceChip(
              label: l10n.unitDrops,
              selected: _unit == DoseUnit.drops,
              fillWidth: true,
              onSelected: () => setState(() => _unit = DoseUnit.drops),
            ),
          ],
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          compact: true,
          onChanged: (value) => setState(() => _at = value),
        ),
        CompactSwitchTile(
          label: l10n.reminderOn,
          value: _reminderEnabled,
          onChanged: _toggleReminder,
        ),
        if (_reminderEnabled) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            title: Text(l10n.reminderTime),
            trailing: Text(
              TimeOfDay(
                hour: reminderClock(_reminderMinutes).hour,
                minute: reminderClock(_reminderMinutes).minute,
              ).format(context),
            ),
            onTap: _pickReminderTime,
          ),
          Text(
            l10n.reminderDailyHint,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 4),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
      ],
    );
  }
}
