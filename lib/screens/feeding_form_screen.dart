import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/feeding.dart';
import '../providers/feeding_provider.dart';
import '../widgets/large_action_button.dart';

class FeedingFormScreen extends ConsumerStatefulWidget {
  const FeedingFormScreen({super.key});

  @override
  ConsumerState<FeedingFormScreen> createState() => _FeedingFormScreenState();
}

class _FeedingFormScreenState extends ConsumerState<FeedingFormScreen> {
  static const _labelStyle = TextStyle(fontSize: 18);

  final _mlController = TextEditingController();
  final _notesController = TextEditingController();

  FeedingKind _kind = FeedingKind.breast;
  BreastSide _side = BreastSide.left;
  int _minutes = 10;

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

    ref
        .read(feedingListProvider.notifier)
        .add(
          Feeding(
            id: '',
            kind: _kind,
            side: _kind == FeedingKind.breast ? _side : BreastSide.none,
            durationSeconds: _minutes * 60,
            quantityMl: quantityMl,
            at: DateTime.now(),
            notes: _notesController.text.trim(),
          ),
        );
    _leave();
  }

  void _setMinutes(int value) {
    setState(() => _minutes = value.clamp(0, 24 * 60));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feeding)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.kind, style: _labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ChoiceChip(
                  label: l10n.breast,
                  selected: _kind == FeedingKind.breast,
                  onSelected: () => setState(() => _kind = FeedingKind.breast),
                ),
                _ChoiceChip(
                  label: l10n.bottle,
                  selected: _kind == FeedingKind.bottle,
                  onSelected: () => setState(() => _kind = FeedingKind.bottle),
                ),
              ],
            ),
            if (_kind == FeedingKind.breast) ...[
              const SizedBox(height: 24),
              Text(l10n.side, style: _labelStyle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _ChoiceChip(
                    label: l10n.left,
                    selected: _side == BreastSide.left,
                    onSelected: () => setState(() => _side = BreastSide.left),
                  ),
                  _ChoiceChip(
                    label: l10n.right,
                    selected: _side == BreastSide.right,
                    onSelected: () => setState(() => _side = BreastSide.right),
                  ),
                  _ChoiceChip(
                    label: l10n.both,
                    selected: _side == BreastSide.both,
                    onSelected: () => setState(() => _side = BreastSide.both),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Text(l10n.duration, style: _labelStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                _StepButton(
                  icon: Icons.remove,
                  onPressed: _minutes > 0
                      ? () => _setMinutes(_minutes - 1)
                      : null,
                ),
                Expanded(
                  child: Text(
                    l10n.minutesValue(_minutes),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add,
                  onPressed: () => _setMinutes(_minutes + 1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _StepTextButton(
                    label: l10n.minusFiveMin,
                    onPressed: _minutes > 0
                        ? () => _setMinutes(_minutes - 5)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StepTextButton(
                    label: l10n.plusFiveMin,
                    onPressed: () => _setMinutes(_minutes + 5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              _kind == FeedingKind.bottle
                  ? l10n.amountMl
                  : l10n.amountMlOptional,
              style: _labelStyle,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _mlController,
              style: _labelStyle,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                hintText: l10n.hintMl,
                labelStyle: _labelStyle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.notes, style: _labelStyle),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              style: _labelStyle,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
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
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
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

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

class _StepTextButton extends StatelessWidget {
  const _StepTextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(minimumSize: const Size(56, 56)),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
