import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/vaccine.dart';
import '../providers/vaccine_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/compact_health_type_bar.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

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
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _scheduledDate = DateTime.now();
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

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError(AppLocalizations.of(context).errorVaccineName);
      return;
    }
    final vaccine = Vaccine(
      id: _isEditing ? widget.entryId! : '',
      name: name,
      scheduledDate: startOfLocalDay(_scheduledDate),
      givenDate: _givenDate,
      notes: _notesController.text.trim(),
      reminderOn: _reminderOn,
    );
    final notifier = ref.read(vaccineListProvider.notifier);
    if (_isEditing) {
      notifier.update(vaccine);
    } else {
      notifier.add(vaccine);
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
    ref.read(vaccineListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.vaccines,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      extraActions: [
        if (_isEditing)
          IconButton(
            tooltip: l10n.delete,
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      children: [
        if (!_isEditing) ...[
          const CompactHealthTypeBar(selected: CompactHealthKind.vaccine),
          const SizedBox(height: 10),
        ],
        CompactField(
          controller: _nameController,
          hint: l10n.medicationName,
        ),
        const SizedBox(height: 8),
        CompactWrapChips(
          children: [
            for (final name in _suggestedNames)
              CompactChoiceChip(
                label: name,
                selected: _nameController.text.trim() == name,
                onSelected: () => setState(() => _nameController.text = name),
              ),
          ],
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.scheduled,
          value: _scheduledDate,
          compact: true,
          dateOnly: true,
          futureDays: 365 * 5,
          onChanged: (value) =>
              setState(() => _scheduledDate = startOfLocalDay(value)),
        ),
        CompactSwitchTile(
          label: l10n.reminderOn,
          value: _reminderOn,
          onChanged: (value) => setState(() => _reminderOn = value),
        ),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
      ],
    );
  }
}
