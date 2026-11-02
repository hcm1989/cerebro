import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/symptom.dart';
import '../providers/symptom_provider.dart';
import '../widgets/compact_health_type_bar.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class SymptomFormScreen extends ConsumerStatefulWidget {
  const SymptomFormScreen({super.key, this.entryId, this.fromCreche = false});

  final String? entryId;
  final bool fromCreche;

  @override
  ConsumerState<SymptomFormScreen> createState() => _SymptomFormScreenState();
}

class _SymptomFormScreenState extends ConsumerState<SymptomFormScreen> {
  final _temperatureController = TextEditingController();
  final _notesController = TextEditingController();

  SymptomKind _kind = SymptomKind.fever;
  DateTime _at = DateTime.now();
  bool _missingEntry = false;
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
    Symptom? found;
    for (final item in ref.read(symptomListProvider)) {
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
    if (found.temperatureC != null) {
      _temperatureController.text = _decimalText(found.temperatureC!);
    }
    _notesController.text = found.notes;
  }

  String _decimalText(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  @override
  void dispose() {
    _temperatureController.dispose();
    _notesController.dispose();
    _creche.dispose();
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

  Future<void> _save() async {
    double? temperatureC;
    final temperatureText = _temperatureController.text.trim();
    if (temperatureText.isNotEmpty) {
      temperatureC = double.tryParse(temperatureText.replaceAll(',', '.'));
      if (temperatureC == null) {
        _showError(AppLocalizations.of(context).errorTemperature);
        return;
      }
    }
    if (_creche.active) {
      final allowed = await allowEventOutsideSleep(
        context: context,
        ref: ref,
        at: _at,
        babyId: '',
      );
      if (!allowed || !mounted) return;
    }
    final id = _creche.bindId(_isEditing ? widget.entryId! : '');
    final symptom = Symptom(
      id: id,
      kind: _kind,
      temperatureC: temperatureC,
      notes: _notesController.text.trim(),
      at: _at,
    );
    final notifier = ref.read(symptomListProvider.notifier);
    if (_isEditing) {
      notifier.update(symptom);
    } else {
      notifier.add(symptom);
    }
    _creche.persist(ref, id);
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
    ref.read(symptomListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.symptom,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      extraActions: [
        if (_isEditing)
          IconButton(
            tooltip: l10n.delete,
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      children: [
        if (_creche.active)
          CrecheOriginFields(
            mood: _creche.mood,
            activity: _creche.activity,
            onMood: (mood) => setState(() => _creche.mood = mood),
          ),
        if (!_isEditing) ...[
          const CompactHealthTypeBar(selected: CompactHealthKind.symptom),
          const SizedBox(height: 10),
        ],
        CompactEqualChips(
          children: [
            CompactChoiceChip(
              label: l10n.fever,
              selected: _kind == SymptomKind.fever,
              fillWidth: true,
              onSelected: () => setState(() => _kind = SymptomKind.fever),
            ),
            CompactChoiceChip(
              label: l10n.colic,
              selected: _kind == SymptomKind.colic,
              fillWidth: true,
              onSelected: () => setState(() => _kind = SymptomKind.colic),
            ),
            CompactChoiceChip(
              label: l10n.otherSymptom,
              selected: _kind == SymptomKind.other,
              fillWidth: true,
              onSelected: () => setState(() => _kind = SymptomKind.other),
            ),
          ],
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: _temperatureController,
          hint: l10n.temperatureC,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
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
