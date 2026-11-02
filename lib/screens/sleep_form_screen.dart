import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_sleep.dart';
import '../models/sleep_session.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/sleep_provider.dart';
import '../utils/sleep_overlap.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class SleepFormScreen extends ConsumerStatefulWidget {
  const SleepFormScreen({
    super.key,
    this.entryId,
    this.forMother = false,
    this.fromCreche = false,
  });

  final String? entryId;
  final bool forMother;
  final bool fromCreche;

  @override
  ConsumerState<SleepFormScreen> createState() => _SleepFormScreenState();
}

class _SleepFormScreenState extends ConsumerState<SleepFormScreen> {
  final _notesController = TextEditingController();

  late bool _mother;
  DateTime _start = DateTime.now();
  DateTime? _end;
  int _minutes = 30;
  int? _quality;
  MotherSleepQuality? _motherQuality;
  bool _asleep = true;
  bool _missingEntry = false;
  bool _saving = false;
  String? _boundId;
  String _babyId = '';
  late final CrecheStamp _creche;

  bool get _isEditing {
    final id = _boundId ?? widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _creche = CrecheStamp(requested: widget.fromCreche);
    _creche.load(ref, widget.entryId);
    _mother = widget.fromCreche ? false : widget.forMother;
    if (widget.entryId != null && widget.entryId!.isNotEmpty) {
      _loadExisting();
    } else {
      _bindInProgress();
    }
  }

  void _loadExisting() {
    final id = widget.entryId!;
    if (_mother) {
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
      _boundId = found.id;
      _start = found.startAt;
      _end = found.endAt;
      _motherQuality = found.quality;
      _notesController.text = found.notes;
      _asleep = found.endAt == null;
      _syncMinutesFromTimes();
      return;
    }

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
    _boundId = found.id;
    _babyId = found.babyId;
    _start = found.start;
    _end = found.end;
    _quality = found.quality;
    _notesController.text = found.notes;
    _asleep = found.end == null;
    _syncMinutesFromTimes();
  }

  void _bindInProgress() {
    if (_mother) {
      final live = inProgressMotherSleep(ref.read(motherSleepListProvider));
      if (live == null) return;
      _boundId = live.id;
      _start = live.startAt;
      _end = null;
      _motherQuality = live.quality;
      _notesController.text = live.notes;
      _asleep = true;
      return;
    }
    for (final item in ref.read(sleepListProvider)) {
      if (item.isInProgress) {
        _boundId = item.id;
        _babyId = item.babyId;
        _start = item.start;
        _end = null;
        _quality = item.quality;
        _notesController.text = item.notes;
        _asleep = true;
        return;
      }
    }
  }

  void _syncMinutesFromTimes() {
    final end = _end ?? DateTime.now();
    final minutes = end.difference(_start).inMinutes;
    _minutes = minutes < 1 ? 1 : minutes;
  }

  @override
  void dispose() {
    _notesController.dispose();
    _creche.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_mother ? '/mother' : '/');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _setAsleep(bool asleep) {
    setState(() {
      _asleep = asleep;
      if (asleep) {
        _end = null;
      } else {
        _end = DateTime.now();
        if (!_end!.isAfter(_start)) {
          _end = _start.add(const Duration(minutes: 1));
        }
        _syncMinutesFromTimes();
      }
    });
  }

  void _setMinutes(int value) {
    final minutes = value.clamp(1, 24 * 60);
    setState(() {
      _minutes = minutes;
      _end = _start.add(Duration(minutes: minutes));
    });
  }

  void _setStart(DateTime start) {
    setState(() {
      _start = start;
      if (!_asleep) {
        _end = start.add(Duration(minutes: _minutes));
      }
    });
  }

  void _setEnd(DateTime end) {
    setState(() {
      _end = end;
      _asleep = false;
      _syncMinutesFromTimes();
    });
  }

  void _setMother(bool mother) {
    if (_isEditing && widget.entryId != null && widget.entryId!.isNotEmpty) {
      return;
    }
    setState(() {
      _mother = mother;
      _boundId = null;
      _babyId = '';
      _notesController.clear();
      _start = DateTime.now();
      _end = null;
      _asleep = true;
      _quality = null;
      _motherQuality = null;
      _bindInProgress();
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
    final l10n = AppLocalizations.of(context);
    final end = _asleep ? null : (_end ?? _start.add(Duration(minutes: _minutes)));
    if (end != null && !end.isAfter(_start)) {
      _showError(l10n.errorEndAfterStart);
      return;
    }
    final notes = _notesController.text.trim();
    var id = _boundId ?? widget.entryId ?? '';
    if (!_mother) id = _creche.bindId(id);
    if (!_mother) {
      final now = DateTime.now();
      final scopedBaby = _babyId.isNotEmpty
          ? _babyId
          : ref.read(activeBabyIdProvider);
      final other = overlappingSleep(
        start: _start,
        end: end,
        sleeps: sleepsOfBaby(ref.read(sleepListProvider), scopedBaby),
        now: now,
        ignoreId: id,
      );
      if (other != null) {
        if (!mounted) return;
        await showSleepBlockedDialog(
          context,
          sleep: other,
          now: now,
          tapSize: sleepOverlapTapSize(ref),
        );
        return;
      }
    }
    if (_mother) {
      final session = MotherSleep(
        id: id,
        startAt: _start,
        endAt: end,
        quality: _motherQuality,
        notes: notes,
      );
      final notifier = ref.read(motherSleepListProvider.notifier);
      if (id.isNotEmpty) {
        notifier.update(session);
      } else {
        notifier.add(session);
      }
    } else {
      final session = SleepSession(
        id: id,
        start: _start,
        end: end,
        quality: _quality,
        notes: notes,
        babyId: _babyId,
      );
      final notifier = ref.read(sleepListProvider.notifier);
      if (id.isNotEmpty) {
        notifier.update(session);
      } else {
        notifier.add(session);
      }
      _creche.persist(ref, id, babyId: _babyId);
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final lockedSubject =
        widget.entryId != null && widget.entryId!.isNotEmpty;
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.sleep,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      children: [
        if (_creche.active && !_mother)
          CrecheOriginFields(
            mood: _creche.mood,
            activity: _creche.activity,
            onMood: (mood) => setState(() => _creche.mood = mood),
          ),
        if (!lockedSubject && !widget.fromCreche) ...[
          CompactSegmented<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.baby)),
              ButtonSegment(value: true, label: Text(l10n.mother)),
            ],
            selected: _mother,
            onChanged: _setMother,
          ),
          const SizedBox(height: 8),
        ],
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.sleepingNow,
              selected: _asleep,
              fillWidth: true,
              onSelected: () => _setAsleep(true),
            ),
            CompactChoiceChip(
              label: l10n.woke,
              selected: !_asleep,
              fillWidth: true,
              onSelected: () => _setAsleep(false),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DateTimePickerField(
          label: l10n.start,
          value: _start,
          compact: true,
          onChanged: _setStart,
        ),
        if (!_asleep) ...[
          const SizedBox(height: 12),
          CompactStepperRow(
            label: l10n.minutesValue(_minutes),
            onMinus: _minutes > 1 ? () => _setMinutes(_minutes - 1) : null,
            onMinusLongPress:
                _minutes > 1 ? () => _setMinutes(_minutes - 5) : null,
            onPlus: () => _setMinutes(_minutes + 1),
            onPlusLongPress: () => _setMinutes(_minutes + 5),
          ),
          const SizedBox(height: 10),
          DateTimePickerField(
            label: l10n.end,
            value: _end ?? _start.add(Duration(minutes: _minutes)),
            compact: true,
            onChanged: _setEnd,
          ),
        ],
        const SizedBox(height: 10),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
      ],
    );
  }
}
