import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/inventory_item.dart';
import '../providers/diaper_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/wipes_defaults_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class DiaperFormScreen extends ConsumerStatefulWidget {
  const DiaperFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<DiaperFormScreen> createState() => _DiaperFormScreenState();
}

class _DiaperFormScreenState extends ConsumerState<DiaperFormScreen> {
  DiaperKind _kind = DiaperKind.wet;
  DateTime _at = DateTime.now();
  int _wipesUsed = 1;
  int _originalWipesUsed = 1;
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
    if (!_isEditing) {
      _wipesUsed = ref.read(wipesDefaultsProvider).forKind(_kind);
      return;
    }
    final id = widget.entryId!;
    Diaper? found;
    for (final item in ref.read(diaperListProvider)) {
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
    _kind = found.kind;
    _at = found.at;
    _babyId = found.babyId;
    _wipesUsed = found.wipesUsed;
    _originalWipesUsed = found.wipesUsed;
  }

  void _leave() {
    if (!context.mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/');
      }
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _setKind(DiaperKind kind) {
    setState(() {
      _kind = kind;
      _wipesUsed = ref.read(wipesDefaultsProvider).forKind(kind);
    });
  }

  void _setWipes(int value) {
    if (value < 0) value = 0;
    setState(() => _wipesUsed = value);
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
    final messenger = ScaffoldMessenger.of(context);
    final allowed = await allowEventOutsideSleep(
      context: context,
      ref: ref,
      at: _at,
      babyId: _babyId,
    );
    if (!allowed || !mounted) return;
    final inventory = ref.read(inventoryListProvider.notifier);
    var wipesInsufficient = false;

    if (_isEditing) {
      ref.read(diaperListProvider.notifier).update(
        Diaper(
          id: widget.entryId!,
          kind: _kind,
          at: _at,
          wipesUsed: _wipesUsed,
          babyId: _babyId,
        ),
      );
      final delta = _wipesUsed - _originalWipesUsed;
      if (delta > 0) {
        wipesInsufficient = inventory.consume(
          InventoryKind.wipes,
          count: delta,
        );
      } else if (delta < 0) {
        inventory.restore(InventoryKind.wipes, count: -delta);
      }
    } else {
      ref.read(diaperListProvider.notifier).add(
        Diaper(
          id: '',
          kind: _kind,
          at: _at,
          wipesUsed: _wipesUsed,
          babyId: _babyId,
        ),
      );
      wipesInsufficient = inventory.consumeDiaperChange(
        wipesUsed: _wipesUsed,
      );
    }

    if (wipesInsufficient) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.wipesStockAtZero)));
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
      title: _isEditing ? l10n.editEntry : l10n.diaper,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      children: [
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.wet,
              selected: _kind == DiaperKind.wet,
              fillWidth: true,
              onSelected: () => _setKind(DiaperKind.wet),
            ),
            CompactChoiceChip(
              label: l10n.dirty,
              selected: _kind == DiaperKind.dirty,
              fillWidth: true,
              onSelected: () => _setKind(DiaperKind.dirty),
            ),
            CompactChoiceChip(
              label: l10n.both,
              selected: _kind == DiaperKind.both,
              fillWidth: true,
              onSelected: () => _setKind(DiaperKind.both),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.usedWipes,
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 0.15,
            color: isDarkSurface(context)
                ? AppColors.muted
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        CompactStepperRow(
          label: '$_wipesUsed',
          onMinus: _wipesUsed > 0 ? () => _setWipes(_wipesUsed - 1) : null,
          onMinusLongPress:
              _wipesUsed > 0 ? () => _setWipes(_wipesUsed - 5) : null,
          onPlus: () => _setWipes(_wipesUsed + 1),
          onPlusLongPress: () => _setWipes(_wipesUsed + 5),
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
