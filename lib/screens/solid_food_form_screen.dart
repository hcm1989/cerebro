import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/solid_food.dart';
import '../providers/solid_food_provider.dart';
import '../theme/app_colors.dart';
import '../utils/solid_food_labels.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/sleep_overlap_dialog.dart';

class SolidFoodFormScreen extends ConsumerStatefulWidget {
  const SolidFoodFormScreen({super.key, this.entryId, this.fromCreche = false});

  final String? entryId;
  final bool fromCreche;

  @override
  ConsumerState<SolidFoodFormScreen> createState() =>
      _SolidFoodFormScreenState();
}

class _SolidFoodFormScreenState extends ConsumerState<SolidFoodFormScreen> {
  final _foodController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _notesFocus = FocusNode();

  SolidFoodGroup _group = SolidFoodGroup.vegetable;
  SolidTexture _texture = SolidTexture.puree;
  SolidReaction _reaction = SolidReaction.accepted;
  SolidAmountUnit _unit = SolidAmountUnit.ml;
  DateTime _at = DateTime.now();
  String _babyId = '';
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
    SolidFood? found;
    for (final item in ref.read(solidFoodListProvider)) {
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
    _foodController.text = found.food;
    _group = found.group;
    _texture = found.texture;
    _reaction = found.reaction;
    _unit = found.amountUnit;
    _at = found.at;
    _babyId = found.babyId;
    _notesController.text = found.notes;
    if (found.amount != null) {
      _amountController.text = '${found.amount}';
    }
  }

  @override
  void dispose() {
    _foodController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _notesFocus.dispose();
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

  void _selectReaction(SolidReaction reaction) {
    setState(() => _reaction = reaction);
    if (reaction == SolidReaction.reaction) {
      _notesFocus.requestFocus();
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final food = _foodController.text.trim();
    if (food.isEmpty) {
      _showError(l10n.errorSolidFood);
      return;
    }
    int? amount;
    final amountText = _amountController.text.trim();
    if (amountText.isNotEmpty) {
      final parsed = int.tryParse(amountText);
      if (parsed == null || parsed <= 0) {
        _showError(l10n.errorSolidAmount);
        return;
      }
      amount = parsed;
    }
    if (_creche.active) {
      final allowed = await allowEventOutsideSleep(
        context: context,
        ref: ref,
        at: _at,
        babyId: _babyId,
      );
      if (!allowed || !mounted) return;
    }
    final id = _creche.bindId(_isEditing ? widget.entryId! : '');
    final entry = SolidFood(
      id: id,
      food: food,
      group: _group,
      texture: _texture,
      amount: amount,
      amountUnit: _unit,
      reaction: _reaction,
      notes: _notesController.text.trim(),
      at: _at,
      babyId: _babyId,
    );
    final notifier = ref.read(solidFoodListProvider.notifier);
    if (_isEditing) {
      notifier.update(entry);
    } else {
      notifier.add(entry);
    }
    _creche.persist(ref, id, babyId: _babyId);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.muted
        : AppColors.lightMuted;
    return CompactRecordScaffold(
      title: l10n.solids,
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
        CompactField(
          controller: _foodController,
          hint: l10n.solidFood,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 12),
        _SectionLabel(text: l10n.solidGroup, color: muted),
        CompactWrapChips(
          children: [
            for (final group in SolidFoodGroup.values)
              CompactChoiceChip(
                label: solidGroupLabel(l10n, group),
                selected: _group == group,
                onSelected: () => setState(() => _group = group),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionLabel(text: l10n.solidTexture, color: muted),
        CompactWrapChips(
          children: [
            for (final texture in SolidTexture.values)
              CompactChoiceChip(
                label: solidTextureLabel(l10n, texture),
                selected: _texture == texture,
                onSelected: () => setState(() => _texture = texture),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionLabel(text: l10n.solidAmount, color: muted),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: CompactField(
                controller: _amountController,
                hint: l10n.solidAmount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: 8),
            CompactChoiceChip(
              label: l10n.unitMl,
              selected: _unit == SolidAmountUnit.ml,
              onSelected: () => setState(() => _unit = SolidAmountUnit.ml),
            ),
            const SizedBox(width: 6),
            CompactChoiceChip(
              label: l10n.solidUnitSpoons,
              selected: _unit == SolidAmountUnit.spoons,
              onSelected: () => setState(() => _unit = SolidAmountUnit.spoons),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SectionLabel(text: l10n.solidReaction, color: muted),
        CompactWrapChips(
          children: [
            CompactChoiceChip(
              label: l10n.solidReactionAccepted,
              selected: _reaction == SolidReaction.accepted,
              onSelected: () => _selectReaction(SolidReaction.accepted),
            ),
            CompactChoiceChip(
              label: l10n.solidReactionRefused,
              selected: _reaction == SolidReaction.refused,
              onSelected: () => _selectReaction(SolidReaction.refused),
            ),
            CompactChoiceChip(
              label: l10n.solidReactionReaction,
              selected: _reaction == SolidReaction.reaction,
              onSelected: () => _selectReaction(SolidReaction.reaction),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CompactField(
          controller: _notesController,
          focusNode: _notesFocus,
          hint: l10n.notes,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 3,
        ),
        const SizedBox(height: 10),
        DateTimePickerField(
          label: l10n.dateAndTime,
          value: _at,
          compact: true,
          onChanged: (value) => setState(() => _at = value),
        ),
        const SizedBox(height: 8),
        _SolidTips(muted: muted),
        const SizedBox(height: 8),
        Text(
          l10n.solidDisclaimer,
          style: TextStyle(fontSize: 12, height: 1.35, color: muted),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}

class _SolidTips extends StatelessWidget {
  const _SolidTips({required this.muted});

  final Color muted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = [
      l10n.solidTipStartAge,
      l10n.solidTipNewGroup,
      l10n.solidTipHoney,
      l10n.solidTipAllergens,
    ];
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        iconColor: muted,
        collapsedIconColor: muted,
        title: Text(
          l10n.solidTipsTitle,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: muted,
          ),
        ),
        children: [
          for (final line in lines)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  line,
                  style: TextStyle(fontSize: 13, height: 1.35, color: muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
