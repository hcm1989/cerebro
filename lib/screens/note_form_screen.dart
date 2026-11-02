import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../providers/feeding_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class NoteFormScreen extends ConsumerStatefulWidget {
  const NoteFormScreen({super.key, this.entryId, this.fromCreche = false});

  final String? entryId;
  final bool fromCreche;

  @override
  ConsumerState<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends ConsumerState<NoteFormScreen> {
  final _textController = TextEditingController();

  DateTime _at = DateTime.now();
  NoteLinkKind _linkedKind = NoteLinkKind.none;
  String? _linkedEntryId;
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
    if (!_isEditing) return;
    final id = widget.entryId!;
    Note? found;
    for (final item in ref.read(noteListProvider)) {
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
    _textController.text = found.text;
    _at = found.at;
    _babyId = found.babyId;
    _linkedKind = found.linkedKind;
    _linkedEntryId = found.linkedEntryId;
  }

  @override
  void dispose() {
    _textController.dispose();
    _creche.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/notes');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
    final text = _textController.text.trim();
    if (text.isEmpty) {
      _showError(AppLocalizations.of(context).errorNoteEmpty);
      return;
    }

    final feedings = ref.read(feedingListProvider);
    final sleeps = ref.read(sleepListProvider);
    final lastFeeding = feedings.isEmpty ? null : feedings.first;
    final lastSleep = sleeps.isEmpty ? null : sleeps.first;

    String? linkedEntryId = _linkedEntryId;
    var linkedKind = _linkedKind;
    if (!_isEditing) {
      switch (linkedKind) {
        case NoteLinkKind.none:
          linkedEntryId = null;
        case NoteLinkKind.feeding:
          linkedEntryId = lastFeeding?.id;
        case NoteLinkKind.sleep:
          linkedEntryId = lastSleep?.id;
      }
      if (linkedEntryId == null) linkedKind = NoteLinkKind.none;
    }

    if (_creche.active) {
      final allowed = await allowEventOutsideSleep(
        context: context,
        ref: ref,
        at: _at,
        babyId: _babyId,
      );
      if (!allowed || !mounted) return;
    }
    final id = _creche.bindId(_isEditing ? widget.entryId! : '');
    final note = Note(
      id: id,
      text: text,
      date: startOfLocalDay(_at),
      at: _at,
      linkedEntryId: linkedEntryId,
      linkedKind: linkedKind,
      babyId: _babyId,
    );
    final notifier = ref.read(noteListProvider.notifier);
    if (_isEditing) {
      notifier.update(note);
    } else {
      notifier.add(note);
    }
    _creche.persist(ref, id, babyId: _babyId);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.addNote,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      children: [
        if (_creche.active)
          CrecheOriginFields(
            mood: _creche.mood,
            activity: _creche.activity,
            onMood: (mood) => setState(() => _creche.mood = mood),
          ),
        CompactField(
          controller: _textController,
          hint: l10n.noteHint,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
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
