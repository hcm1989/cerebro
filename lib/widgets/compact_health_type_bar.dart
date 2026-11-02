import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'compact_ui.dart';

enum CompactHealthKind { medication, symptom, vaccine, appointment }

class CompactHealthTypeBar extends StatelessWidget {
  const CompactHealthTypeBar({
    super.key,
    required this.selected,
  });

  final CompactHealthKind selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CompactWrapChips(
      children: [
        CompactChoiceChip(
          label: l10n.medication,
          selected: selected == CompactHealthKind.medication,
          onSelected: () => _go(context, CompactHealthKind.medication),
        ),
        CompactChoiceChip(
          label: l10n.symptom,
          selected: selected == CompactHealthKind.symptom,
          onSelected: () => _go(context, CompactHealthKind.symptom),
        ),
        CompactChoiceChip(
          label: l10n.vaccines,
          selected: selected == CompactHealthKind.vaccine,
          onSelected: () => _go(context, CompactHealthKind.vaccine),
        ),
        CompactChoiceChip(
          label: l10n.appointments,
          selected: selected == CompactHealthKind.appointment,
          onSelected: () => _go(context, CompactHealthKind.appointment),
        ),
      ],
    );
  }

  void _go(BuildContext context, CompactHealthKind kind) {
    if (kind == selected) return;
    final path = switch (kind) {
      CompactHealthKind.medication => '/medication',
      CompactHealthKind.symptom => '/symptom',
      CompactHealthKind.vaccine => '/vaccine',
      CompactHealthKind.appointment => '/appointment',
    };
    final creche =
        GoRouterState.of(context).uri.queryParameters['origin'] == 'creche';
    context.pushReplacement(creche ? '$path?origin=creche' : path);
  }
}
