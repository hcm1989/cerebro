import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_walk.dart';
import '../providers/mother_walk_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MotherWalkFormScreen extends ConsumerStatefulWidget {
  const MotherWalkFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherWalkFormScreen> createState() =>
      _MotherWalkFormScreenState();
}

class _MotherWalkFormScreenState extends ConsumerState<MotherWalkFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _kmController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _startedAt = DateTime.now().subtract(const Duration(minutes: 30));
  DateTime _endedAt = DateTime.now();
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
    _kmController.text = _kmText(found.distanceKm);
    _notesController.text = found.notes;
  }

  String _kmText(double km) {
    if (km == km.roundToDouble()) return km.toInt().toString();
    return km.toString();
  }

  @override
  void dispose() {
    _kmController.dispose();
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

  void _save() {
    final l10n = AppLocalizations.of(context);
    final raw = _kmController.text.trim().replaceAll(',', '.');
    final km = double.tryParse(raw);
    if (km == null || km < 0) {
      _showError(l10n.errorDistanceKm);
      return;
    }
    if (!_endedAt.isAfter(_startedAt)) {
      _showError(l10n.errorEndAfterStart);
      return;
    }
    final seconds = _endedAt.difference(_startedAt).inSeconds;
    final walk = MotherWalk(
      id: _isEditing ? widget.entryId! : '',
      startedAt: _startedAt,
      endedAt: _endedAt,
      distanceKm: km,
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
    ref.read(motherWalkListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.logWalk),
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
            if (_isEditing) ...[
              Text(
                _source == WalkSource.gps
                    ? l10n.walkSourceGps
                    : l10n.walkSourceManual,
                style: _labelStyle,
              ),
              const SizedBox(height: 24),
            ],
            Text(l10n.distanceKm, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _kmController,
              style: _labelStyle,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                hintText: l10n.hintKm,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.start,
              value: _startedAt,
              onChanged: (value) => setState(() => _startedAt = value),
            ),
            const SizedBox(height: 24),
            DateTimePickerField(
              label: l10n.end,
              value: _endedAt,
              onChanged: (value) => setState(() => _endedAt = value),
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
