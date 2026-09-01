import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

Future<void> showHealthActionsSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? AppColors.surface
        : Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HealthRow(
                icon: Icons.thermostat,
                label: l10n.symptom,
                onTap: () {
                  Navigator.of(context).pop();
                  context.push('/symptom');
                },
              ),
              _HealthRow(
                icon: Icons.medication,
                label: l10n.medication,
                onTap: () {
                  Navigator.of(context).pop();
                  context.push('/medication');
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      minTileHeight: 56,
      leading: Icon(
        icon,
        color: dark ? AppColors.accent : Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
