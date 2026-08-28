import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/baby_profile.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../services/hive_service.dart';
import '../utils/date_utils.dart';
import '../widgets/date_time_picker_field.dart';
import '../widgets/large_action_button.dart';

class BabyProfileScreen extends ConsumerStatefulWidget {
  const BabyProfileScreen({super.key});

  @override
  ConsumerState<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends ConsumerState<BabyProfileScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _nameController = TextEditingController();
  final _weeksController = TextEditingController();

  DateTime _birthDate = startOfLocalDay(DateTime.now());
  BabySex _sex = BabySex.unspecified;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(babyProfileProvider);
    if (existing == null) return;
    _nameController.text = existing.name;
    _birthDate = startOfLocalDay(existing.birthDate.toLocal());
    _sex = existing.sex;
    _dueDate = existing.dueDate == null
        ? null
        : startOfLocalDay(existing.dueDate!.toLocal());
    if (existing.gestationalWeeks != null) {
      _weeksController.text = '${existing.gestationalWeeks}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weeksController.dispose();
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

  int? _parseWeeks() {
    final raw = _weeksController.text.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final birth = startOfLocalDay(_birthDate.toLocal());
    final today = startOfLocalDay(DateTime.now());
    if (birth.isAfter(today)) {
      _showError(l10n.errorBirthDateFuture);
      return;
    }
    final weeks = _parseWeeks();
    if (_weeksController.text.trim().isNotEmpty) {
      if (weeks == null || weeks < 22 || weeks > 44) {
        _showError(l10n.errorGestationalWeeks);
        return;
      }
    }
    final profile = BabyProfile(
      id: HiveService.currentBabyProfileKey,
      name: _nameController.text.trim(),
      birthDate: birth,
      sex: _sex,
      dueDate: _dueDate == null ? null : startOfLocalDay(_dueDate!.toLocal()),
      gestationalWeeks: weeks,
    );
    ref.read(babyProfileProvider.notifier).save(profile);
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final chipMin = night ? 64.0 : 56.0;
    final existing = ref.watch(babyProfileProvider);
    final editing = existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.editBabyProfile : l10n.addBabyProfile),
        actions: [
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
            Text(l10n.babyName, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: _labelStyle,
              textCapitalization: TextCapitalization.words,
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
              label: l10n.birthDate,
              value: _birthDate,
              dateOnly: true,
              futureDays: 0,
              firstDate: DateTime(2010),
              onChanged: (value) => setState(
                () => _birthDate = startOfLocalDay(value),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.sex, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.sexUnspecified,
                  selected: _sex == BabySex.unspecified,
                  minHeight: chipMin,
                  onSelected: () =>
                      setState(() => _sex = BabySex.unspecified),
                ),
                _ChoiceChip(
                  label: l10n.sexMale,
                  selected: _sex == BabySex.male,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _sex = BabySex.male),
                ),
                _ChoiceChip(
                  label: l10n.sexFemale,
                  selected: _sex == BabySex.female,
                  minHeight: chipMin,
                  onSelected: () => setState(() => _sex = BabySex.female),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_dueDate == null)
              SizedBox(
                width: double.infinity,
                height: chipMin,
                child: OutlinedButton(
                  onPressed: () => setState(() {
                    _dueDate = _birthDate;
                  }),
                  child: Text(l10n.setDueDate),
                ),
              )
            else ...[
              DateTimePickerField(
                label: l10n.dueDateOptional,
                value: _dueDate!,
                dateOnly: true,
                futureDays: 280,
                firstDate: DateTime(2010),
                onChanged: (value) => setState(
                  () => _dueDate = startOfLocalDay(value),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: chipMin,
                child: OutlinedButton(
                  onPressed: () => setState(() => _dueDate = null),
                  child: Text(l10n.clearDueDate),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(l10n.gestationalWeeksOptional, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _weeksController,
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
            const SizedBox(height: 12),
            Text(
              l10n.notMedicalAdvice,
              style: Theme.of(context).textTheme.bodySmall,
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
