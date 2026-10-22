import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/height_entry.dart';
import '../models/weight_entry.dart';
import '../providers/height_provider.dart';
import '../providers/weight_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class WeightFormScreen extends ConsumerStatefulWidget {
  const WeightFormScreen({super.key, this.entryId, this.initialSubject});

  final String? entryId;
  final WeightSubject? initialSubject;

  @override
  ConsumerState<WeightFormScreen> createState() => _WeightFormScreenState();
}

class _WeightFormScreenState extends ConsumerState<WeightFormScreen> {
  final _cmController = TextEditingController();

  WeightSubject _subject = WeightSubject.baby;
  DateTime _date = DateTime.now();
  double _kg = 4.20;
  String? _heightId;
  bool _missingEntry = false;

  bool get _isEditing {
    final id = widget.entryId;
    return id != null && id.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _subject = widget.initialSubject ?? WeightSubject.baby;
    _kg = _lastKg(_subject) ??
        (_subject == WeightSubject.baby ? 4.20 : 60.0);
    _loadHeightForDate(_date);
    if (!_isEditing) return;
    final id = widget.entryId!;
    WeightEntry? found;
    for (final item in ref.read(weightListProvider)) {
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
    _subject = found.subject;
    _date = found.date;
    _kg = found.kg;
    _loadHeightForDate(_date);
  }

  double? _lastKg(WeightSubject subject) {
    for (final item in ref.read(weightListProvider)) {
      if (item.subject == subject) return item.kg;
    }
    return null;
  }

  void _loadHeightForDate(DateTime date) {
    HeightEntry? found;
    for (final item in ref.read(heightListProvider)) {
      if (isSameLocalDay(item.date, date)) {
        found = item;
        break;
      }
    }
    _heightId = found?.id;
    _cmController.text = found == null ? '' : _decimalText(found.cm);
  }

  String _decimalText(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  @override
  void dispose() {
    _cmController.dispose();
    super.dispose();
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _setKg(double value) {
    setState(() => _kg = (value.clamp(0.01, 300) * 100).round() / 100);
  }

  void _setSubject(WeightSubject subject) {
    setState(() {
      _subject = subject;
      if (!_isEditing) {
        _kg = _lastKg(subject) ?? (subject == WeightSubject.baby ? 4.20 : 60.0);
      }
    });
  }

  void _save() {
    if (_kg <= 0) {
      _showError(AppLocalizations.of(context).errorWeightKg);
      return;
    }
    final entry = WeightEntry(
      id: _isEditing ? widget.entryId! : '',
      kg: _kg,
      subject: _subject,
      date: startOfLocalDay(_date),
    );
    final notifier = ref.read(weightListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
    }

    if (_subject == WeightSubject.baby) {
      final raw = _cmController.text.trim().replaceAll(',', '.');
      if (raw.isNotEmpty) {
        final cm = double.tryParse(raw);
        if (cm != null && cm > 0) {
          final height = HeightEntry(
            id: _heightId ?? '',
            cm: cm,
            date: startOfLocalDay(_date),
          );
          final heights = ref.read(heightListProvider.notifier);
          if (_heightId != null) {
            heights.update(height);
          } else {
            heights.add(height);
          }
        }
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
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.weight,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactSegmented<WeightSubject>(
          segments: [
            ButtonSegment(
              value: WeightSubject.baby,
              label: Text(l10n.baby),
            ),
            ButtonSegment(
              value: WeightSubject.mother,
              label: Text(l10n.mother),
            ),
          ],
          selected: _subject,
          onChanged: _setSubject,
        ),
        const SizedBox(height: 12),
        CompactStepperRow(
          label: l10n.kilograms(_kg.toStringAsFixed(2)),
          onMinus: _kg > 0.01 ? () => _setKg(_kg - 0.01) : null,
          onMinusLongPress: _kg > 0.05 ? () => _setKg(_kg - 0.05) : null,
          onPlus: () => _setKg(_kg + 0.01),
          onPlusLongPress: () => _setKg(_kg + 0.05),
        ),
        if (_subject == WeightSubject.baby) ...[
          const SizedBox(height: 10),
          CompactField(
            controller: _cmController,
            hint: l10n.heightCm,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
          ),
        ],
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.date,
          value: _date,
          compact: true,
          dateOnly: true,
          onChanged: (value) {
            setState(() {
              _date = value;
              _loadHeightForDate(value);
            });
          },
        ),
      ],
    );
  }
}
