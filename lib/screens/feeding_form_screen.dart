import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/feeding.dart';
import '../providers/feeding_provider.dart';
import '../providers/formula_stock_provider.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class FeedingFormScreen extends ConsumerStatefulWidget {
  const FeedingFormScreen({super.key, this.entryId, this.fromCreche = false});

  final String? entryId;
  final bool fromCreche;

  @override
  ConsumerState<FeedingFormScreen> createState() => _FeedingFormScreenState();
}

class _FeedingFormScreenState extends ConsumerState<FeedingFormScreen> {
  final _mlController = TextEditingController();
  final _notesController = TextEditingController();

  FeedingKind _kind = FeedingKind.breast;
  BreastSide _side = BreastSide.left;
  int _minutes = 10;
  int _pieces = 1;
  DateTime _at = DateTime.now();
  bool _missingEntry = false;
  bool _saving = false;
  String _babyId = '';
  late final CrecheStamp _creche;
  FeedingKind _originalKind = FeedingKind.breast;
  int? _originalQuantityMl;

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
    Feeding? found;
    for (final item in ref.read(feedingListProvider)) {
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
    _babyId = found.babyId;
    _originalKind = found.kind;
    _side = found.side == BreastSide.none ? BreastSide.left : found.side;
    _minutes = found.durationSeconds ~/ 60;
    if (found.kind == FeedingKind.fruit &&
        found.quantityMl != null &&
        found.quantityMl! > 0) {
      _pieces = found.quantityMl!;
    }
    _at = found.at;
    if (found.quantityMl != null) {
      _mlController.text = '${found.quantityMl}';
    }
    _originalQuantityMl = found.quantityMl;
    _notesController.text = found.notes;
  }

  @override
  void dispose() {
    _mlController.dispose();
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

  int _formulaMlOf(FeedingKind kind, int? quantityMl) {
    if (kind != FeedingKind.bottle) return 0;
    if (quantityMl == null || quantityMl <= 0) return 0;
    return quantityMl;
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
    int? quantityMl;
    if (_kind == FeedingKind.fruit) {
      quantityMl = _pieces > 0 ? _pieces : null;
    } else if (_kind == FeedingKind.bottle || _kind == FeedingKind.soup) {
      final mlText = _mlController.text.trim();
      if (mlText.isNotEmpty) {
        final parsed = int.tryParse(mlText);
        if (parsed == null || parsed <= 0) {
          _showError(l10n.errorAmountMl);
          return;
        }
        quantityMl = parsed;
      }
    }

    final feeding = Feeding(
      id: _creche.bindId(_isEditing ? widget.entryId! : ''),
      kind: _kind,
      side: _kind == FeedingKind.breast ? _side : BreastSide.none,
      durationSeconds: _kind == FeedingKind.soup || _kind == FeedingKind.fruit
          ? 0
          : _minutes * 60,
      quantityMl: quantityMl,
      at: _at,
      notes: _notesController.text.trim(),
      babyId: _babyId,
    );
    final allowed = await allowEventOutsideSleep(
      context: context,
      ref: ref,
      at: feeding.at,
      babyId: _babyId,
    );
    if (!allowed || !mounted) return;
    final notifier = ref.read(feedingListProvider.notifier);
    if (_isEditing) {
      notifier.update(feeding);
    } else {
      notifier.add(feeding);
    }

    final oldMl = _isEditing
        ? _formulaMlOf(_originalKind, _originalQuantityMl)
        : 0;
    final newMl = _formulaMlOf(_kind, quantityMl);
    final delta = newMl - oldMl;
    final formula = ref.read(formulaStockProvider.notifier);
    var formulaInsufficient = false;
    if (delta > 0) {
      formulaInsufficient = formula.consume(delta);
    } else if (delta < 0) {
      formula.restore(-delta);
    }
    if (formulaInsufficient) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.formulaStockAtZero)));
    }
    _creche.persist(ref, feeding.id, babyId: _babyId);
    _leave();
  }

  void _setMinutes(int value) {
    setState(() => _minutes = value.clamp(0, 24 * 60));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return CompactRecordScaffold(
      title: _isEditing ? l10n.editEntry : l10n.feeding,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: () {
        _save();
      },
      children: [
        CrecheOriginFields(
          creche: _creche.active,
          onPlace: (creche) => setState(() => _creche.active = creche),
          mood: _creche.mood,
          activity: _creche.activity,
          onMood: (mood) => setState(() => _creche.mood = mood),
        ),
        CompactSegmented<FeedingKind>(
          segments: [
            ButtonSegment(value: FeedingKind.breast, label: Text(l10n.breast)),
            ButtonSegment(value: FeedingKind.bottle, label: Text(l10n.bottle)),
            ButtonSegment(value: FeedingKind.soup, label: Text(l10n.soup)),
            ButtonSegment(value: FeedingKind.fruit, label: Text(l10n.fruit)),
          ],
          selected: _kind,
          onChanged: (next) => setState(() => _kind = next),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.push(
              _creche.active ? '/solid?origin=creche' : '/solid',
            ),
            child: Text(l10n.solids),
          ),
        ),
        if (_kind == FeedingKind.breast) ...[
          const SizedBox(height: 8),
          CompactEqualChips(
            children: [
              CompactChoiceChip(
                label: l10n.left,
                selected: _side == BreastSide.left,
                fillWidth: true,
                onSelected: () => setState(() => _side = BreastSide.left),
              ),
              CompactChoiceChip(
                label: l10n.right,
                selected: _side == BreastSide.right,
                fillWidth: true,
                onSelected: () => setState(() => _side = BreastSide.right),
              ),
              CompactChoiceChip(
                label: l10n.both,
                selected: _side == BreastSide.both,
                fillWidth: true,
                onSelected: () => setState(() => _side = BreastSide.both),
              ),
            ],
          ),
        ],
        if (_kind == FeedingKind.soup) ...[
          const SizedBox(height: 8),
          Text(
            l10n.soupHint,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (_kind == FeedingKind.fruit) ...[
          const SizedBox(height: 8),
          Text(
            l10n.fruitHint,
            style: TextStyle(
              fontSize: 13,
              height: 1.3,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          CompactWrapChips(
            children: [
              for (final name in [
                l10n.fruitApple,
                l10n.fruitPear,
                l10n.fruitBanana,
              ])
                CompactChoiceChip(
                  label: name,
                  selected: _notesController.text.trim() == name,
                  onSelected: () => setState(() {
                    _notesController.text = name;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 10),
          CompactStepperRow(
            label: l10n.fruitPieces(_pieces),
            onMinus: _pieces > 0 ? () => setState(() => _pieces -= 1) : null,
            onPlus: () => setState(() => _pieces += 1),
          ),
        ],
        if (_kind != FeedingKind.soup && _kind != FeedingKind.fruit) ...[
          const SizedBox(height: 12),
          CompactStepperRow(
            label: l10n.minutesValue(_minutes),
            onMinus: _minutes > 0 ? () => _setMinutes(_minutes - 1) : null,
            onMinusLongPress: _minutes > 0
                ? () => _setMinutes(_minutes - 5)
                : null,
            onPlus: () => _setMinutes(_minutes + 1),
            onPlusLongPress: () => _setMinutes(_minutes + 5),
          ),
        ],
        if (_kind == FeedingKind.bottle || _kind == FeedingKind.soup) ...[
          const SizedBox(height: 10),
          CompactField(
            controller: _mlController,
            hint: l10n.hintMl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ],
        const SizedBox(height: 10),
        CompactField(controller: _notesController, hint: l10n.notes),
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
