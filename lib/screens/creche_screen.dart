import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/creche_intake.dart';
import '../models/creche_stock.dart';
import '../providers/creche_provider.dart';
import '../providers/family_provider.dart';
import '../providers/formula_stock_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

enum _PackKind { diaper, wipes, milk }

class CrecheScreen extends ConsumerStatefulWidget {
  const CrecheScreen({super.key});

  @override
  ConsumerState<CrecheScreen> createState() => _CrecheScreenState();
}

class _CrecheScreenState extends ConsumerState<CrecheScreen> {
  final _nightController = TextEditingController();
  final _medsController = TextEditingController();
  final _notesController = TextEditingController();

  CrecheFeedKind _feedKind = CrecheFeedKind.breast;
  DateTime _lastFeedAt = DateTime.now();
  String _babyId = '';
  _PackKind? _packKind;
  int _packQty = 42;

  @override
  void initState() {
    super.initState();
    final today = startOfLocalDay(DateTime.now());
    for (final intake in ref.read(crecheIntakeListProvider)) {
      if (!isSameLocalDay(intake.day, today)) continue;
      _feedKind = intake.lastFeedKind;
      _lastFeedAt = intake.lastFeedAt;
      _babyId = intake.babyId;
      _nightController.text = intake.nightSleep;
      _medsController.text = intake.medsAllergies;
      _notesController.text = intake.dayNotes;
      break;
    }
  }

  @override
  void dispose() {
    _nightController.dispose();
    _medsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _openPack(_PackKind kind) {
    setState(() {
      _packKind = kind;
      _packQty = switch (kind) {
        _PackKind.diaper => 42,
        _PackKind.wipes => 80,
        _PackKind.milk => 1,
      };
    });
  }

  void _savePack() {
    final kind = _packKind;
    if (kind == null || _packQty <= 0) return;
    final stock = ref.read(crecheStockProvider.notifier);
    switch (kind) {
      case _PackKind.diaper:
        stock.addDiapers(_packQty);
      case _PackKind.wipes:
        stock.addWipes(_packQty);
      case _PackKind.milk:
        stock.addMilk(_packQty);
    }
    setState(() => _packKind = null);
  }

  void _saveIntake() {
    ref.read(crecheIntakeListProvider.notifier).save(
      CrecheIntake(
        id: '',
        day: startOfLocalDay(DateTime.now()),
        lastFeedAt: _lastFeedAt,
        lastFeedKind: _feedKind,
        nightSleep: _nightController.text.trim(),
        medsAllergies: _medsController.text.trim(),
        dayNotes: _notesController.text.trim(),
        babyId: _babyId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showMilk = ref.watch(formulaStockProvider)?.hasStock ?? false;
    if (_packKind != null) {
      return CompactRecordScaffold(
        title: l10n.crecheBroughtToday,
        cancelLabel: l10n.cancel,
        onCancel: () => setState(() => _packKind = null),
        saveLabel: l10n.save,
        onSave: _savePack,
        children: [
          CompactWrapChips(
            children: [
              CompactChoiceChip(
                label: l10n.diapers,
                selected: _packKind == _PackKind.diaper,
                onSelected: () => _openPack(_PackKind.diaper),
              ),
              CompactChoiceChip(
                label: l10n.wipesStock,
                selected: _packKind == _PackKind.wipes,
                onSelected: () => _openPack(_PackKind.wipes),
              ),
              if (showMilk)
                CompactChoiceChip(
                  label: l10n.crecheMilk,
                  selected: _packKind == _PackKind.milk,
                  onSelected: () => _openPack(_PackKind.milk),
                ),
            ],
          ),
          const SizedBox(height: 12),
          CompactStepperRow(
            label: '$_packQty',
            onMinus: _packQty > 1 ? () => setState(() => _packQty -= 1) : null,
            onMinusLongPress: _packQty > 5
                ? () => setState(() => _packQty -= 5)
                : null,
            onPlus: () => setState(() => _packQty += 1),
            onPlusLongPress: () => setState(() => _packQty += 5),
          ),
        ],
      );
    }

    final stock = ref.watch(crecheStockProvider);
    final stockNotifier = ref.read(crecheStockProvider.notifier);
    final hasFamily = ref.watch(familyProvider).hasFamily;
    final muted = isDarkSurface(context) ? AppColors.muted : AppColors.lightMuted;

    return CompactPageScaffold(
      title: l10n.creche,
      children: [
        _Label(text: l10n.crecheLeft, color: muted),
        _Label(text: l10n.crecheDiapers, color: muted),
        CompactStepperRow(
          label: '${stock.diapers}',
          onMinus: stock.diapers > 0
              ? () => stockNotifier.setDiapers(stock.diapers - 1)
              : null,
          onMinusLongPress: stock.diapers > 0
              ? () => stockNotifier.setDiapers(stock.diapers - 5)
              : null,
          onPlus: () => stockNotifier.setDiapers(stock.diapers + 1),
          onPlusLongPress: () => stockNotifier.setDiapers(stock.diapers + 5),
        ),
        const SizedBox(height: 8),
        _Label(text: l10n.crecheWipes, color: muted),
        CompactStepperRow(
          label: '${stock.wipes}',
          onMinus: stock.wipes > 0
              ? () => stockNotifier.setWipes(stock.wipes - 1)
              : null,
          onMinusLongPress: stock.wipes > 0
              ? () => stockNotifier.setWipes(stock.wipes - 5)
              : null,
          onPlus: () => stockNotifier.setWipes(stock.wipes + 1),
          onPlusLongPress: () => stockNotifier.setWipes(stock.wipes + 5),
        ),
        if (showMilk) ...[
          const SizedBox(height: 8),
          _Label(text: l10n.crecheMilk, color: muted),
          CompactStepperRow(
            label: '${stock.milk}',
            onMinus: stock.milk > 0
                ? () => stockNotifier.setMilk(stock.milk - 1)
                : null,
            onPlus: () => stockNotifier.setMilk(stock.milk + 1),
          ),
          const SizedBox(height: 6),
          CompactWrapChips(
            children: [
              CompactChoiceChip(
                label: l10n.crecheCans,
                selected: stock.milkUnit == CrecheMilkUnit.cans,
                onSelected: () => stockNotifier.setMilkUnit(CrecheMilkUnit.cans),
              ),
              CompactChoiceChip(
                label: l10n.crecheGrams,
                selected: stock.milkUnit == CrecheMilkUnit.grams,
                onSelected: () =>
                    stockNotifier.setMilkUnit(CrecheMilkUnit.grams),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _openPack(_PackKind.diaper),
            child: Text(l10n.crecheBroughtToday),
          ),
        ),
        const SizedBox(height: 16),
        _Label(text: l10n.crecheIntake, color: muted),
        CompactWrapChips(
          children: [
            CompactChoiceChip(
              label: l10n.breast,
              selected: _feedKind == CrecheFeedKind.breast,
              onSelected: () => setState(() => _feedKind = CrecheFeedKind.breast),
            ),
            CompactChoiceChip(
              label: l10n.bottle,
              selected: _feedKind == CrecheFeedKind.bottle,
              onSelected: () => setState(() => _feedKind = CrecheFeedKind.bottle),
            ),
            CompactChoiceChip(
              label: l10n.solids,
              selected: _feedKind == CrecheFeedKind.solid,
              onSelected: () => setState(() => _feedKind = CrecheFeedKind.solid),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DateTimePickerField(
          label: l10n.crecheLastFeed,
          value: _lastFeedAt,
          compact: true,
          onChanged: (value) => setState(() => _lastFeedAt = value),
        ),
        const SizedBox(height: 8),
        CompactField(
          controller: _nightController,
          hint: l10n.crecheNightSleepHint,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 8),
        CompactField(
          controller: _medsController,
          hint: l10n.crecheMedsAllergies,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 8),
        CompactField(
          controller: _notesController,
          hint: l10n.crecheDayNotesHint,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _saveIntake,
            child: Text(l10n.save),
          ),
        ),
        const SizedBox(height: 8),
        _Label(text: l10n.crecheLog, color: muted),
        CompactWrapChips(
          children: [
            _logChip(l10n.feeding, '/feeding?origin=creche'),
            _logChip(l10n.sleep, '/sleep?origin=creche'),
            _logChip(l10n.diaper, '/diaper?origin=creche'),
            _logChip(l10n.solids, '/solid?origin=creche'),
            _logChip(l10n.noteLabel, '/notes/new?origin=creche'),
            _logChip(l10n.health, '/medication?origin=creche'),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.push('/family'),
            child: Text(
              hasFamily ? l10n.crecheSharedFamily : l10n.crecheInviteCaregiver,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.crecheDisclaimer,
          style: TextStyle(fontSize: 12, height: 1.35, color: muted),
        ),
      ],
    );
  }

  Widget _logChip(String label, String path) {
    return CompactChoiceChip(
      label: label,
      selected: false,
      onSelected: () => context.push(path),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.color});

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
