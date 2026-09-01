import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_sleep.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/duration_format.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MotherSleepFormScreen extends ConsumerStatefulWidget {
  const MotherSleepFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherSleepFormScreen> createState() =>
      _MotherSleepFormScreenState();
}

class _MotherSleepFormScreenState extends ConsumerState<MotherSleepFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _notesController = TextEditingController();

  DateTime _start = DateTime.now();
  DateTime? _end = DateTime.now();
  MotherSleepQuality? _quality;
  bool _wasInProgress = false;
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
    MotherSleep? found;
    for (final item in ref.read(motherSleepListProvider)) {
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
    _start = found.startAt;
    _end = found.endAt;
    _quality = found.quality;
    _notesController.text = found.notes;
    _wasInProgress = found.endAt == null;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/mother');
    }
  }

  void _endNow(MotherSleep session) {
    ref.read(motherSleepListProvider.notifier).wake(session);
    _leave();
  }

  void _startNow() {
    ref.read(motherSleepListProvider.notifier).startNow();
    _leave();
  }

  void _save() {
    final needsEnd = !_isEditing || !_wasInProgress;
    if (needsEnd && _end == null) {
      _showError(AppLocalizations.of(context).errorEndAfterStart);
      return;
    }
    final session = MotherSleep(
      id: _isEditing ? widget.entryId! : '',
      startAt: _start,
      endAt: _end,
      quality: _quality,
      notes: _notesController.text.trim(),
    );
    final notifier = ref.read(motherSleepListProvider.notifier);
    if (_isEditing) {
      notifier.update(session);
    } else {
      notifier.add(session);
    }
    _leave();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
    ref.read(motherSleepListProvider.notifier).remove(widget.entryId!);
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
    final dateTimeFormat = DateFormat.yMMMd(locale).add_jm();
    final sessions = ref.watch(motherSleepListProvider);
    final inProgress = _isEditing ? null : inProgressMotherSleep(sessions);
    final previewEnd = _end;
    final previewDuration = previewEnd == null
        ? null
        : resolveMotherSleepEnd(_start, previewEnd).difference(_start);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.motherSleep),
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
            if (!_isEditing) ...[
              if (inProgress != null) ...[
                Text(
                  l10n.inProgressSince(
                    dateTimeFormat.format(inProgress.startAt),
                  ),
                  style: _labelStyle,
                ),
                const SizedBox(height: 12),
                LargeActionButton(
                  icon: Icons.stop,
                  label: l10n.wakeUp,
                  onPressed: () => _endNow(inProgress),
                ),
              ] else
                LargeActionButton(
                  icon: Icons.play_arrow,
                  label: l10n.startNow,
                  onPressed: _startNow,
                ),
              const SizedBox(height: 32),
              Text(l10n.logCompletedSleep, style: _labelStyle),
              const SizedBox(height: 16),
            ],
            DateTimePickerField(
              label: l10n.start,
              value: _start,
              onChanged: (value) => setState(() => _start = value),
            ),
            const SizedBox(height: 24),
            if (_isEditing && _wasInProgress && _end == null) ...[
              Text(l10n.end, style: _labelStyle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _ChoiceChip(
                    label: l10n.now,
                    selected: false,
                    minHeight: chipMin,
                    onSelected: () => setState(() => _end = DateTime.now()),
                  ),
                ],
              ),
            ] else ...[
              DateTimePickerField(
                label: l10n.end,
                value: _end ?? DateTime.now(),
                onChanged: (value) => setState(() => _end = value),
              ),
              if (_isEditing && _wasInProgress) ...[
                const SizedBox(height: 8),
                _ChoiceChip(
                  label: l10n.optional,
                  selected: _end == null,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _end = null),
                ),
              ],
            ],
            if (previewDuration != null) ...[
              const SizedBox(height: 12),
              Text(
                '${l10n.duration} · ${formatHoursMinutes(previewDuration)}',
                style: _labelStyle,
              ),
            ],
            const SizedBox(height: 24),
            Text(l10n.qualityOptional, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final quality in MotherSleepQuality.values)
                  _ChoiceChip(
                    label: _qualityLabel(l10n, quality),
                    selected: _quality == quality,
                    minHeight: chipMin,
                    onSelected: () => setState(
                      () => _quality = _quality == quality ? null : quality,
                    ),
                  ),
              ],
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
        onSelected: (_) => onSelected(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

String _qualityLabel(AppLocalizations l10n, MotherSleepQuality quality) {
  return switch (quality) {
    MotherSleepQuality.bad => l10n.qualityBad,
    MotherSleepQuality.ok => l10n.qualityOk,
    MotherSleepQuality.good => l10n.qualityGood,
  };
}
