import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/sleep_cue.dart';
import '../providers/sleep_cue_provider.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class SleepCueFormScreen extends ConsumerStatefulWidget {
  const SleepCueFormScreen({super.key});

  @override
  ConsumerState<SleepCueFormScreen> createState() => _SleepCueFormScreenState();
}

class _SleepCueFormScreenState extends ConsumerState<SleepCueFormScreen> {
  final _notesController = TextEditingController();
  final _selected = <SleepCueKind>{};
  SleepCueFollowedBy _followedBy = SleepCueFollowedBy.nothing;
  DateTime _at = DateTime.now();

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

  void _toggle(SleepCueKind kind) {
    setState(() {
      if (_selected.contains(kind)) {
        _selected.remove(kind);
      } else {
        _selected.add(kind);
      }
    });
  }

  void _save() {
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).errorSleepCueRequired),
        ),
      );
      return;
    }
    ref.read(sleepCueListProvider.notifier).add(
      SleepCue(
        id: '',
        dateTime: _at,
        cues: SleepCue.normalizeCues(_selected),
        followedBy: _followedBy,
        notes: _notesController.text.trim(),
      ),
    );
    _leave();
  }

  String _cueLabel(AppLocalizations l10n, SleepCueKind kind) {
    return switch (kind) {
      SleepCueKind.yawn => l10n.cueYawn,
      SleepCueKind.eyeRub => l10n.cueEyeRub,
      SleepCueKind.stare => l10n.cueStare,
      SleepCueKind.fuss => l10n.cueFuss,
      SleepCueKind.arch => l10n.cueArch,
      SleepCueKind.lateCry => l10n.cueLateCry,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CompactRecordScaffold(
      title: l10n.sleepCues,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactWrapChips(
          children: [
            for (final kind in SleepCueKind.values)
              CompactChoiceChip(
                label: _cueLabel(l10n, kind),
                selected: _selected.contains(kind),
                onSelected: () => _toggle(kind),
              ),
          ],
        ),
        const SizedBox(height: 10),
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.followedBySleep,
              selected: _followedBy == SleepCueFollowedBy.sleep,
              fillWidth: true,
              onSelected: () =>
                  setState(() => _followedBy = SleepCueFollowedBy.sleep),
            ),
            CompactChoiceChip(
              label: l10n.followedByFeeding,
              selected: _followedBy == SleepCueFollowedBy.feeding,
              fillWidth: true,
              onSelected: () =>
                  setState(() => _followedBy = SleepCueFollowedBy.feeding),
            ),
            CompactChoiceChip(
              label: l10n.followedByNothing,
              selected: _followedBy == SleepCueFollowedBy.nothing,
              fillWidth: true,
              onSelected: () =>
                  setState(() => _followedBy = SleepCueFollowedBy.nothing),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          compact: true,
          onChanged: (value) => setState(() => _at = value),
        ),
      ],
    );
  }
}
