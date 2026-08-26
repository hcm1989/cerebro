import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/sleep_session.dart';
import '../providers/sleep_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class SleepFormScreen extends ConsumerStatefulWidget {
  const SleepFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<SleepFormScreen> createState() => _SleepFormScreenState();
}

class _SleepFormScreenState extends ConsumerState<SleepFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _notesController = TextEditingController();

  DateTime _start = DateTime.now();
  DateTime? _end = DateTime.now();
  int? _quality;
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
    SleepSession? found;
    for (final item in ref.read(sleepListProvider)) {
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
    _start = found.start;
    _end = found.end;
    _quality = found.quality;
    _notesController.text = found.notes;
    _wasInProgress = found.end == null;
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
      context.go('/');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  SleepSession? _inProgressOf(List<SleepSession> sessions) {
    for (final session in sessions) {
      if (session.isInProgress) return session;
    }
    return null;
  }

  void _endNow(SleepSession session) {
    ref
        .read(sleepListProvider.notifier)
        .update(session.copyWith(end: DateTime.now()));
    _leave();
  }

  void _startNow() {
    ref
        .read(sleepListProvider.notifier)
        .add(SleepSession(id: '', start: DateTime.now()));
    _leave();
  }

  void _save() {
    final needsEnd = !_isEditing || !_wasInProgress;
    if (needsEnd && _end == null) {
      _showError(AppLocalizations.of(context).errorEndAfterStart);
      return;
    }
    if (_end != null && !_end!.isAfter(_start)) {
      _showError(AppLocalizations.of(context).errorEndAfterStart);
      return;
    }

    final session = SleepSession(
      id: _isEditing ? widget.entryId! : '',
      start: _start,
      end: _end,
      quality: _quality,
      notes: _notesController.text.trim(),
    );
    final notifier = ref.read(sleepListProvider.notifier);
    if (_isEditing) {
      notifier.update(session);
    } else {
      notifier.add(session);
    }
    _leave();
  }

  Future<void> _pickEnd() async {
    final initial = _end ?? DateTime.now();
    final firstDate = DateTime(2020);
    final lastDate = DateTime.now().add(const Duration(days: 1));
    var initialDate = initial;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _end = combineLocalDateAndTime(date, time.hour, time.minute);
    });
  }

  DateFormat _dateTimeFormat(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).add_jm();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final dateTimeFormat = _dateTimeFormat(context);
    final sessions = ref.watch(sleepListProvider);
    final inProgress = _isEditing ? null : _inProgressOf(sessions);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.sleep),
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
            if (!_isEditing) ...[
              if (inProgress != null) ...[
                Text(
                  l10n.inProgressSince(dateTimeFormat.format(inProgress.start)),
                  style: _labelStyle,
                ),
                const SizedBox(height: 12),
                LargeActionButton(
                  icon: Icons.stop,
                  label: l10n.endNow,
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
            if (!_isEditing) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _ChoiceChip(
                    label: l10n.now,
                    selected: false,
                    onSelected: () => setState(() => _start = DateTime.now()),
                  ),
                  _ChoiceChip(
                    label: l10n.minusFifteenMin,
                    selected: false,
                    onSelected: () => setState(
                      () => _start = DateTime.now().subtract(
                        const Duration(minutes: 15),
                      ),
                    ),
                  ),
                  _ChoiceChip(
                    label: l10n.minusThirtyMin,
                    selected: false,
                    onSelected: () => setState(
                      () => _start = DateTime.now().subtract(
                        const Duration(minutes: 30),
                      ),
                    ),
                  ),
                  _ChoiceChip(
                    label: l10n.minusOneHour,
                    selected: false,
                    onSelected: () => setState(
                      () => _start = DateTime.now().subtract(
                        const Duration(hours: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
                    onSelected: () => setState(() => _end = DateTime.now()),
                  ),
                  _ChoiceChip(
                    label: l10n.time,
                    selected: false,
                    onSelected: () => _pickEnd(),
                  ),
                ],
              ),
            ] else ...[
              DateTimePickerField(
                label: l10n.end,
                value: _end ?? DateTime.now(),
                onChanged: (value) => setState(() => _end = value),
              ),
              if (!_isEditing) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ChoiceChip(
                      label: l10n.now,
                      selected: false,
                      onSelected: () => setState(() => _end = DateTime.now()),
                    ),
                  ],
                ),
              ] else if (_wasInProgress) ...[
                const SizedBox(height: 8),
                _ChoiceChip(
                  label: l10n.optional,
                  selected: false,
                  onSelected: () => setState(() => _end = null),
                ),
              ],
            ],
            const SizedBox(height: 24),
            Text(l10n.qualityOptional, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var n = 1; n <= 5; n++)
                  _ChoiceChip(
                    label: '$n',
                    selected: _quality == n,
                    onSelected: () =>
                        setState(() => _quality = _quality == n ? null : n),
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
        onSelected: (_) => onSelected(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
