import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../widgets/compact_health_type_bar.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class AppointmentFormScreen extends ConsumerStatefulWidget {
  const AppointmentFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<AppointmentFormScreen> createState() =>
      _AppointmentFormScreenState();
}

class _AppointmentFormScreenState
    extends ConsumerState<AppointmentFormScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _at = DateTime.now();
  String _place = '';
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
    Appointment? found;
    for (final item in ref.read(appointmentListProvider)) {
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
    _titleController.text = found.title;
    _at = found.at;
    _place = found.place;
    _notesController.text = found.notes;
    _reminderOn = found.reminderOn;
  }

  @override
  void dispose() {
    _titleController.dispose();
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
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showError(AppLocalizations.of(context).errorAppointmentTitle);
      return;
    }
    final appointment = Appointment(
      id: _isEditing ? widget.entryId! : '',
      title: title,
      at: _at,
      place: _place,
      notes: _notesController.text.trim(),
      reminderOn: _reminderOn,
    );
    final notifier = ref.read(appointmentListProvider.notifier);
    if (_isEditing) {
      notifier.update(appointment);
    } else {
      notifier.add(appointment);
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
    ref.read(appointmentListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.appointments,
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
          const CompactHealthTypeBar(selected: CompactHealthKind.appointment),
          const SizedBox(height: 10),
        ],
        CompactField(
          controller: _titleController,
          hint: l10n.title,
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          compact: true,
          futureDays: 365 * 5,
          onChanged: (value) => setState(() => _at = value),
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
