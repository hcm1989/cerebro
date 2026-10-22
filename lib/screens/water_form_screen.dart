import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_water.dart';
import '../models/water_entry.dart';
import '../providers/mother_water_provider.dart';
import '../providers/water_provider.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class WaterFormScreen extends ConsumerStatefulWidget {
  const WaterFormScreen({
    super.key,
    this.entryId,
    this.forMother = false,
  });

  final String? entryId;
  final bool forMother;

  @override
  ConsumerState<WaterFormScreen> createState() => _WaterFormScreenState();
}

class _WaterFormScreenState extends ConsumerState<WaterFormScreen> {
  static const _quickAmounts = [30, 50, 100, 150];

  late bool _mother;
  int _ml = 50;
  DateTime _at = DateTime.now();
  bool _missingEntry = false;
  bool _saving = false;
  String _babyId = '';

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _mother = widget.forMother;
    if (!_isEditing) return;
    final id = widget.entryId!;
    if (_mother) {
      MotherWater? found;
      for (final item in ref.read(motherWaterListProvider)) {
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
      _at = found.at;
      _ml = found.ml;
      return;
    }
    WaterEntry? found;
    for (final item in ref.read(waterListProvider)) {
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
    _at = found.at;
    _ml = found.ml;
    _babyId = found.babyId;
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

  void _setMl(int value) {
    setState(() => _ml = value.clamp(5, 2000));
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
    if (_ml <= 0) {
      _showError(AppLocalizations.of(context).errorAmountMl);
      return;
    }
    if (!_mother) {
      final allowed = await allowEventOutsideSleep(
        context: context,
        ref: ref,
        at: _at,
        babyId: _babyId,
      );
      if (!allowed || !mounted) return;
    }
    if (_mother) {
      final entry = MotherWater(
        id: _isEditing ? widget.entryId! : '',
        ml: _ml,
        at: _at,
      );
      final notifier = ref.read(motherWaterListProvider.notifier);
      if (_isEditing) {
        notifier.update(entry);
      } else {
        notifier.add(entry);
      }
    } else {
      final entry = WaterEntry(
        id: _isEditing ? widget.entryId! : '',
        ml: _ml,
        at: _at,
        babyId: _babyId,
      );
      final notifier = ref.read(waterListProvider.notifier);
      if (_isEditing) {
        notifier.update(entry);
      } else {
        notifier.add(entry);
      }
    }
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final lockedSubject = _isEditing;
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.water,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      children: [
        if (!lockedSubject) ...[
          CompactSegmented<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.baby)),
              ButtonSegment(value: true, label: Text(l10n.mother)),
            ],
            selected: _mother,
            onChanged: (next) => setState(() => _mother = next),
          ),
          const SizedBox(height: 8),
        ],
        CompactStepperRow(
          label: l10n.milliliters(_ml),
          onMinus: _ml > 5 ? () => _setMl(_ml - 10) : null,
          onMinusLongPress: _ml > 5 ? () => _setMl(_ml - 50) : null,
          onPlus: () => _setMl(_ml + 10),
          onPlusLongPress: () => _setMl(_ml + 50),
        ),
        const SizedBox(height: 8),
        CompactEqualChips(
          children: [
            for (final ml in _quickAmounts)
              CompactChoiceChip(
                label: l10n.milliliters(ml),
                selected: _ml == ml,
                fillWidth: true,
                onSelected: () => _setMl(ml),
              ),
          ],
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
