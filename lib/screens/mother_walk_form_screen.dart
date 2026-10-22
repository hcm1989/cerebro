import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_walk.dart';
import '../providers/mother_walk_provider.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class MotherWalkFormScreen extends ConsumerStatefulWidget {
  const MotherWalkFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherWalkFormScreen> createState() =>
      _MotherWalkFormScreenState();
}

class _MotherWalkFormScreenState extends ConsumerState<MotherWalkFormScreen> {
  final _notesController = TextEditingController();

  DateTime _startedAt = DateTime.now().subtract(const Duration(minutes: 30));
  DateTime _endedAt = DateTime.now();
  double _km = 1.0;
  WalkSource _source = WalkSource.manual;
  List<WalkPoint> _points = const [];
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
    MotherWalk? found;
    for (final item in ref.read(motherWalkListProvider)) {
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
    _startedAt = found.startedAt;
    _endedAt = found.endedAt;
    _source = found.source;
    _points = found.points;
    _km = found.distanceKm;
    _notesController.text = found.notes;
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

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _setKm(double value) {
    setState(() => _km = (value.clamp(0, 50) * 100).round() / 100);
  }

  void _save() {
    if (!_endedAt.isAfter(_startedAt)) {
      _showError(AppLocalizations.of(context).errorEndAfterStart);
      return;
    }
    final seconds = _endedAt.difference(_startedAt).inSeconds;
    final walk = MotherWalk(
      id: _isEditing ? widget.entryId! : '',
      startedAt: _startedAt,
      endedAt: _endedAt,
      distanceKm: _km,
      durationSeconds: seconds < 0 ? 0 : seconds,
      source: _source,
      points: _points,
      notes: _notesController.text.trim(),
    );
    final notifier = ref.read(motherWalkListProvider.notifier);
    if (_isEditing) {
      notifier.update(walk);
    } else {
      notifier.add(walk);
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.logWalk,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactStepperRow(
          label: l10n.kilometers(_km.toStringAsFixed(2)),
          onMinus: _km > 0 ? () => _setKm(_km - 0.05) : null,
          onMinusLongPress: _km > 0.2 ? () => _setKm(_km - 0.25) : null,
          onPlus: () => _setKm(_km + 0.05),
          onPlusLongPress: () => _setKm(_km + 0.25),
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.start,
          value: _startedAt,
          compact: true,
          onChanged: (value) => setState(() => _startedAt = value),
        ),
        const SizedBox(height: 8),
        DateTimePickerField(
          label: l10n.end,
          value: _endedAt,
          compact: true,
          onChanged: (value) => setState(() => _endedAt = value),
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: _notesController,
          hint: l10n.notes,
        ),
      ],
    );
  }
}
