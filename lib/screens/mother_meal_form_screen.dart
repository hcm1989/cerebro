import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_meal.dart';
import '../providers/mother_meal_provider.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class MotherMealFormScreen extends ConsumerStatefulWidget {
  const MotherMealFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherMealFormScreen> createState() =>
      _MotherMealFormScreenState();
}

class _MotherMealFormScreenState extends ConsumerState<MotherMealFormScreen> {
  final _descriptionController = TextEditingController();
  final _kcalController = TextEditingController();

  MealType _mealType = MealType.breakfast;
  DateTime _at = DateTime.now();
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
    MotherMeal? found;
    for (final item in ref.read(motherMealListProvider)) {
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
    _mealType = found.mealType;
    _descriptionController.text = found.description;
    if (found.kcal != null) {
      _kcalController.text = '${found.kcal}';
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _kcalController.dispose();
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
    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      _showError(AppLocalizations.of(context).errorMeal);
      return;
    }
    final kcalText = _kcalController.text.trim();
    int? kcal;
    if (kcalText.isNotEmpty) {
      final parsed = int.tryParse(kcalText);
      if (parsed == null || parsed < 0) {
        _showError(AppLocalizations.of(context).kcalOptional);
        return;
      }
      kcal = parsed;
    }
    final meal = MotherMeal(
      id: _isEditing ? widget.entryId! : '',
      at: _at,
      description: description,
      kcal: kcal,
      mealType: _mealType,
    );
    final notifier = ref.read(motherMealListProvider.notifier);
    if (_isEditing) {
      notifier.update(meal);
    } else {
      notifier.add(meal);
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
      title: _isEditing ? l10n.editEntry : l10n.addMeal,
      cancelLabel: l10n.cancel,
      onCancel: _leave,
      saveLabel: l10n.save,
      onSave: _save,
      children: [
        CompactWrapChips(
          children: [
            for (final type in MealType.values)
              CompactChoiceChip(
                label: _mealTypeLabel(l10n, type),
                selected: _mealType == type,
                onSelected: () => setState(() => _mealType = type),
              ),
          ],
        ),
        const SizedBox(height: 10),
        CompactField(
          controller: _descriptionController,
          hint: l10n.description,
        ),
        const SizedBox(height: 8),
        CompactField(
          controller: _kcalController,
          hint: l10n.kcalOptional,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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

String _mealTypeLabel(AppLocalizations l10n, MealType type) {
  return switch (type) {
    MealType.breakfast => l10n.breakfast,
    MealType.lunch => l10n.lunch,
    MealType.dinner => l10n.dinner,
    MealType.snack => l10n.snack,
  };
}
