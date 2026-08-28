import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class AppointmentFormScreen extends ConsumerStatefulWidget {
  const AppointmentFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<AppointmentFormScreen> createState() =>
      _AppointmentFormScreenState();
}

class _AppointmentFormScreenState
    extends ConsumerState<AppointmentFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _titleController = TextEditingController();
  final _placeController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _at = DateTime.now();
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
    _placeController.text = found.place;
    _notesController.text = found.notes;
    _reminderOn = found.reminderOn;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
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
      place: _placeController.text.trim(),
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
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.appointments),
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
            Text(l10n.title, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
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
            DateTimePickerField(
              label: l10n.dateAndTime,
              value: _at,
              futureDays: 365 * 5,
              onChanged: (value) => setState(() => _at = value),
            ),
            const SizedBox(height: 24),
            Text(l10n.place, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _placeController,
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
              constraints: BoxConstraints(minHeight: tapSize),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reminderOn, style: _labelStyle),
                value: _reminderOn,
                onChanged: (value) => setState(() => _reminderOn = value),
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
