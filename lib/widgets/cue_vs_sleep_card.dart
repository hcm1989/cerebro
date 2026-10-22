import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/reminder_provider.dart';
import '../providers/sleep_cue_provider.dart';
import '../utils/night_quiet_window.dart';
import '../utils/sleep_cue_stats.dart';

class CueVsSleepCard extends ConsumerWidget {
  const CueVsSleepCard({super.key, this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cues = ref.watch(sleepCueListProvider);
    if (cues.isEmpty) return const SizedBox.shrink();
    final window = ref.watch(nightQuietWindowProvider);
    final comparison = cueVsSleepStart(cues: cues, window: window);
    final cueClock = comparison.cueMinutes;
    if (cueClock == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.typicalCueVsSleep(
            NightQuietWindow.formatClock(cueClock),
            NightQuietWindow.formatClock(comparison.sleepStartMinutes),
          ),
          style: style ?? const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.notMedicalAdvice,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
