import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/theme_settings_provider.dart';

class SleepCueChip extends ConsumerWidget {
  const SleepCueChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 48.0;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tapSize),
      child: ActionChip(
        avatar: const Icon(Icons.visibility_outlined, size: 20),
        label: Text(l10n.sleepCues, style: const TextStyle(fontSize: 16)),
        visualDensity: VisualDensity.comfortable,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onPressed: () => context.push('/sleep-cue'),
      ),
    );
  }
}
