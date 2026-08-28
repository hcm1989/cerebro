import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/mother_meal.dart';
import '../providers/mother_meal_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class MotherMealFormScreen extends ConsumerStatefulWidget {
  const MotherMealFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<MotherMealFormScreen> createState() =>
      _MotherMealFormScreenState();
}

class _MotherMealFormScreenState extends ConsumerState<MotherMealFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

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
      context.go('/');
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
    ref.read(motherMealListProvider.notifier).remove(widget.entryId!);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final chipMin = night ? 64.0 : 56.0;
    if (_missingEntry) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editEntry : l10n.addMeal),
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
            Text(l10n.description, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              style: _labelStyle,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelStyle: _labelStyle,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final type in MealType.values)
                  _ChoiceChip(
                    label: _mealTypeLabel(l10n, type),
                    selected: _mealType == type,
                    minHeight: chipMin,
                    onSelected: () => setState(() => _mealType = type),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(l10n.kcalOptional, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _kcalController,
              style: _labelStyle,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.minHeight = 56,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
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

String _mealTypeLabel(AppLocalizations l10n, MealType type) {
  return switch (type) {
    MealType.breakfast => l10n.breakfast,
    MealType.lunch => l10n.lunch,
    MealType.dinner => l10n.dinner,
    MealType.snack => l10n.snack,
  };
}
