import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../providers/feeding_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/large_action_button.dart';

class NoteFormScreen extends ConsumerStatefulWidget {
  const NoteFormScreen({super.key});

  @override
  ConsumerState<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends ConsumerState<NoteFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _textController = TextEditingController();

  late DateTime _date;
  NoteLinkKind _linkedKind = NoteLinkKind.none;

  @override
  void initState() {
    super.initState();
    _date = startOfLocalDay(DateTime.now());
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showError(AppLocalizations.of(context).errorNoteEmpty);
      return;
    }

    final feedings = ref.read(feedingListProvider);
    final sleeps = ref.read(sleepListProvider);
    final lastFeeding = feedings.isEmpty ? null : feedings.first;
    final lastSleep = sleeps.isEmpty ? null : sleeps.first;

    String? linkedEntryId;
    var linkedKind = _linkedKind;
    switch (linkedKind) {
      case NoteLinkKind.none:
        linkedEntryId = null;
      case NoteLinkKind.feeding:
        linkedEntryId = lastFeeding?.id;
      case NoteLinkKind.sleep:
        linkedEntryId = lastSleep?.id;
    }
    if (linkedEntryId == null) {
      linkedKind = NoteLinkKind.none;
    }

    ref.read(noteListProvider.notifier).add(
      Note(
        id: '',
        text: text,
        date: _date,
        at: DateTime.now(),
        linkedEntryId: linkedEntryId,
        linkedKind: linkedKind,
      ),
    );
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/notes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = startOfLocalDay(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final feedings = ref.watch(feedingListProvider);
    final sleeps = ref.watch(sleepListProvider);
    final lastFeeding = feedings.isEmpty ? null : feedings.first;
    final lastSleep = sleeps.isEmpty ? null : sleeps.first;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addNote)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.notes, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              style: _labelStyle,
              minLines: 6,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.noteHint,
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
                  selected: isSameLocalDay(_date, today),
                  onSelected: () => setState(() => _date = today),
                ),
                _ChoiceChip(
                  label: l10n.yesterday,
                  selected: isSameLocalDay(_date, yesterday),
                  onSelected: () => setState(() => _date = yesterday),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.linkTo, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.noneLink,
                  selected: _linkedKind == NoteLinkKind.none,
                  onSelected: () =>
                      setState(() => _linkedKind = NoteLinkKind.none),
                ),
                _ChoiceChip(
                  label: l10n.lastFeeding,
                  selected: _linkedKind == NoteLinkKind.feeding,
                  onSelected: lastFeeding == null
                      ? null
                      : () =>
                            setState(() => _linkedKind = NoteLinkKind.feeding),
                ),
                _ChoiceChip(
                  label: l10n.lastSleep,
                  selected: _linkedKind == NoteLinkKind.sleep,
                  onSelected: lastSleep == null
                      ? null
                      : () => setState(() => _linkedKind = NoteLinkKind.sleep),
                ),
              ],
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
    this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: FilterChip(
        showCheckmark: false,
        label: Text(label, style: const TextStyle(fontSize: 18)),
        selected: selected,
        onSelected: onSelected == null
            ? null
            : (value) {
                if (value) onSelected!();
              },
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
