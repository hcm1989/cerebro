import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/height_entry.dart';
import '../providers/height_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class HeightFormScreen extends ConsumerStatefulWidget {
  const HeightFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<HeightFormScreen> createState() => _HeightFormScreenState();
}

class _HeightFormScreenState extends ConsumerState<HeightFormScreen> {
  DateTime _date = startOfLocalDay(DateTime.now());
  double _cm = 50;
  bool _missingEntry = false;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    final heights = ref.read(heightListProvider);
    if (heights.isNotEmpty) _cm = heights.first.cm;
    if (!_isEditing) return;
    final id = widget.entryId!;
    HeightEntry? found;
    for (final item in heights) {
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
    _date = startOfLocalDay(found.date);
    _cm = found.cm;
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/growth');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _setCm(double value) {
    setState(() => _cm = (value.clamp(20, 120) * 10).round() / 10);
  }

  void _save() {
    if (_cm <= 0) {
      _showError(AppLocalizations.of(context).errorHeight);
      return;
    }
    final entry = HeightEntry(
      id: _isEditing ? widget.entryId! : '',
      cm: _cm,
      date: startOfLocalDay(_date),
    );
    final notifier = ref.read(heightListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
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
      title: _isEditing ? l10n.editEntry : l10n.height,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactStepperRow(
          label: l10n.centimetres(_cm.toStringAsFixed(1)),
          onMinus: _cm > 20 ? () => _setCm(_cm - 0.1) : null,
          onMinusLongPress: _cm > 21 ? () => _setCm(_cm - 1) : null,
          onPlus: () => _setCm(_cm + 0.1),
          onPlusLongPress: () => _setCm(_cm + 1),
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.date,
          value: _date,
          compact: true,
          dateOnly: true,
          onChanged: (value) =>
              setState(() => _date = startOfLocalDay(value)),
        ),
      ],
    );
  }
}
