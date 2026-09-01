import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/feeding.dart';
import '../providers/feeding_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/compact_ui.dart';
import '../widgets/date_time_picker_field.dart';

class FeedingFormScreen extends ConsumerStatefulWidget {
  const FeedingFormScreen({super.key, this.entryId});

  final String? entryId;

  @override
  ConsumerState<FeedingFormScreen> createState() => _FeedingFormScreenState();
}

class _FeedingFormScreenState extends ConsumerState<FeedingFormScreen> {
  final _mlController = TextEditingController();
  final _notesController = TextEditingController();

  FeedingKind _kind = FeedingKind.breast;
  BreastSide _side = BreastSide.left;
  int _minutes = 10;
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
    _side = found.side == BreastSide.none ? BreastSide.left : found.side;
    _minutes = found.durationSeconds ~/ 60;
    _at = found.at;
    if (found.quantityMl != null) {
      _mlController.text = '${found.quantityMl}';
    }
    _notesController.text = found.notes;
  }

  @override
  void dispose() {
    _mlController.dispose();
    _notesController.dispose();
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
    final l10n = AppLocalizations.of(context);
    final mlText = _mlController.text.trim();
    int? quantityMl;
    if (mlText.isNotEmpty) {
      final parsed = int.tryParse(mlText);
      if (parsed == null || parsed <= 0) {
        _showError(l10n.errorAmountMl);
        return;
      }
      quantityMl = parsed;
    }

    final feeding = Feeding(
      id: _isEditing ? widget.entryId! : '',
      kind: _kind,
      side: _kind == FeedingKind.breast ? _side : BreastSide.none,
      durationSeconds: _minutes * 60,
      quantityMl: quantityMl,
      at: _at,
      notes: _notesController.text.trim(),
    );
    final notifier = ref.read(feedingListProvider.notifier);
    if (_isEditing) {
      notifier.update(feeding);
    } else {
      notifier.add(feeding);
    }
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.editEntry : l10n.feeding,
          style: const TextStyle(letterSpacing: 0.2, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _leave,
            child: Text(l10n.cancel),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CompactChoiceChip(
                      label: l10n.breast,
                      selected: _kind == FeedingKind.breast,
                      onSelected: () =>
                          setState(() => _kind = FeedingKind.breast),
                    ),
                    CompactChoiceChip(
                      label: l10n.bottle,
                      selected: _kind == FeedingKind.bottle,
                      onSelected: () =>
                          setState(() => _kind = FeedingKind.bottle),
                    ),
                  ],
                ),
                if (_kind == FeedingKind.breast) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CompactChoiceChip(
                        label: l10n.left,
                        selected: _side == BreastSide.left,
                        onSelected: () =>
                            setState(() => _side = BreastSide.left),
                      ),
                      CompactChoiceChip(
                        label: l10n.right,
                        selected: _side == BreastSide.right,
                        onSelected: () =>
                            setState(() => _side = BreastSide.right),
                      ),
                      CompactChoiceChip(
                        label: l10n.both,
                        selected: _side == BreastSide.both,
                        onSelected: () =>
                            setState(() => _side = BreastSide.both),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                Row(
                  children: [
                    CircleStepButton(
                      icon: Icons.remove,
                      onPressed: _minutes > 0
                          ? () => _setMinutes(_minutes - 1)
                          : null,
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.minutesValue(_minutes),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            color: dark
                                ? AppColors.onSurface
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    CircleStepButton(
                      icon: Icons.add,
                      onPressed: () => _setMinutes(_minutes + 1),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CompactChoiceChip(
                      label: l10n.minusFiveMin,
                      selected: false,
                      onSelected: () => _setMinutes(_minutes - 5),
                    ),
                    CompactChoiceChip(
                      label: l10n.plusFiveMin,
                      selected: false,
                      onSelected: () => _setMinutes(_minutes + 5),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CompactField(
                  controller: _mlController,
                  hint: l10n.hintMl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(
                    l10n.save,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
