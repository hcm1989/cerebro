import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/sleep_session.dart';
import '../providers/sleep_provider.dart';
import '../widgets/large_action_button.dart';

class SleepFormScreen extends ConsumerStatefulWidget {
  const SleepFormScreen({super.key});

  @override
  ConsumerState<SleepFormScreen> createState() => _SleepFormScreenState();
}

class _SleepFormScreenState extends ConsumerState<SleepFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _notesController = TextEditingController();

  late DateTime _start;
  late DateTime _end;
  int? _quality;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = now;
    _end = now;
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

  void _saveCompleted() {
    if (!_end.isAfter(_start)) {
      _showError(AppLocalizations.of(context).errorEndAfterStart);
      return;
    }
    ref
        .read(sleepListProvider.notifier)
        .add(
          SleepSession(
            id: '',
            start: _start,
            end: _end,
            quality: _quality,
            notes: _notesController.text.trim(),
          ),
        );
    _leave();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = isStart ? _start : _end;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final value = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _start = value;
      } else {
        _end = value;
      }
    });
  }

  DateFormat _dateTimeFormat(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).add_jm();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateTimeFormat = _dateTimeFormat(context);
    final sessions = ref.watch(sleepListProvider);
    final inProgress = _inProgressOf(sessions);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sleep)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
            Text(l10n.start, style: _labelStyle),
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
            const SizedBox(height: 8),
            _DateTimeButton(
              label: dateTimeFormat.format(_start),
              onPressed: () => _pickDateTime(isStart: true),
            ),
            const SizedBox(height: 24),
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
              ],
            ),
            const SizedBox(height: 8),
            _DateTimeButton(
              label: dateTimeFormat.format(_end),
              onPressed: () => _pickDateTime(isStart: false),
            ),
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
              onPressed: _saveCompleted,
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

class _DateTimeButton extends StatelessWidget {
  const _DateTimeButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(56, 56)),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
