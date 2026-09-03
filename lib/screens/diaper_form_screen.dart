import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/inventory_item.dart';
import '../providers/diaper_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class DiaperFormScreen extends ConsumerStatefulWidget {
  const DiaperFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<DiaperFormScreen> createState() => _DiaperFormScreenState();
}

class _DiaperFormScreenState extends ConsumerState<DiaperFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  DiaperKind _kind = DiaperKind.wet;
  DateTime _at = DateTime.now();
  bool _deductFromStock = true;
  bool _usedWipes = true;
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
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _saveNow(DiaperKind kind) {
    ref
        .read(diaperListProvider.notifier)
        .add(Diaper(id: '', kind: kind, at: DateTime.now()));
    _applyStock();
    _leave();
  }

  void _applyStock() {
    if (!_deductFromStock) return;
    final inventory = ref.read(inventoryListProvider.notifier);
    inventory.consume(InventoryKind.diaper);
    if (_usedWipes) {
      inventory.consume(InventoryKind.wipes);
    }
  }

  void _saveEdit() {
    ref.read(diaperListProvider.notifier).update(
      Diaper(id: widget.entryId!, kind: _kind, at: _at),
    );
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
        title: Text(_isEditing ? l10n.editEntry : l10n.diaper),
        actions: [
          TextButton(
            onPressed: _leave,
            child: Text(l10n.cancel),
          ),
        ],
      ),
      body: SafeArea(
        child: _isEditing ? _buildEdit(l10n) : _buildCreate(l10n),
      ),
    );
  }

  Widget _buildCreate(AppLocalizations l10n) {
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stockToggles(l10n, tapSize),
        const SizedBox(height: 24),
        Text(
          l10n.tapToSaveNow,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 24),
        LargeActionButton(
          icon: Icons.water_drop,
          label: l10n.wet,
          onPressed: () => _saveNow(DiaperKind.wet),
        ),
        const SizedBox(height: 12),
        LargeActionButton(
          icon: Icons.baby_changing_station,
          label: l10n.dirty,
          onPressed: () => _saveNow(DiaperKind.dirty),
        ),
        const SizedBox(height: 12),
        LargeActionButton(
          icon: Icons.layers,
          label: l10n.both,
          onPressed: () => _saveNow(DiaperKind.both),
        ),
      ],
    );
  }

  Widget _stockToggles(AppLocalizations l10n, double tapSize) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: tapSize),
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.deductFromStock, style: _labelStyle),
            value: _deductFromStock,
            onChanged: (value) {
              setState(() => _deductFromStock = value ?? false);
            },
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: tapSize),
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.usedWipes, style: _labelStyle),
            value: _usedWipes,
            onChanged: !_deductFromStock
                ? null
                : (value) {
                    setState(() => _usedWipes = value ?? false);
                  },
          ),
        ),
      ],
    );
  }

  Widget _buildEdit(AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.kind, style: _labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ChoiceChip(
              label: l10n.wet,
              selected: _kind == DiaperKind.wet,
              onSelected: () => setState(() => _kind = DiaperKind.wet),
            ),
            _ChoiceChip(
              label: l10n.dirty,
              selected: _kind == DiaperKind.dirty,
              onSelected: () => setState(() => _kind = DiaperKind.dirty),
            ),
            _ChoiceChip(
              label: l10n.both,
              selected: _kind == DiaperKind.both,
              onSelected: () => setState(() => _kind = DiaperKind.both),
            ),
          ],
        ),
        const SizedBox(height: 24),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          onChanged: (value) => setState(() => _at = value),
        ),
        const SizedBox(height: 32),
        LargeActionButton(
          icon: Icons.check,
          label: l10n.save,
          onPressed: _saveEdit,
        ),
      ],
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
        onSelected: (value) {
          if (value) onSelected();
        },
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
