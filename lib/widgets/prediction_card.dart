import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/next_event_prediction.dart';
import '../providers/prediction_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/duration_format.dart';

class PredictionCard extends ConsumerWidget {
  const PredictionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final predictions = ref.watch(predictionProvider);
    final nightMode = ref.watch(themeSettingsProvider).nightMode;
    final padding = nightMode ? 20.0 : 16.0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PredictionRow(
              icon: Icons.restaurant,
              title: l10n.nextFeeding,
              prediction: predictions.feeding,
            ),
            SizedBox(height: nightMode ? 16 : 12),
            _PredictionRow(
              icon: Icons.bedtime,
              title: l10n.nextSleep,
              prediction: predictions.sleep,
            ),
          ],
        ),
      ),
    );
  }
}

class _PredictionRow extends StatelessWidget {
  const _PredictionRow({
    required this.icon,
    required this.title,
    required this.prediction,
  });

  final IconData icon;
  final String title;
  final NextEventPrediction prediction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                _phrase(l10n, prediction),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 18,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _phrase(AppLocalizations l10n, NextEventPrediction prediction) {
  if (prediction.confidence == PredictionConfidence.none) {
    return l10n.notEnoughData;
  }
  final fromNow = prediction.fromNow;
  if (fromNow != null && fromNow.isNegative) {
    return l10n.overdueNow;
  }
  final duration = formatHoursMinutes((fromNow ?? Duration.zero).abs());
  if (prediction.confidence == PredictionConfidence.low) {
    return l10n.roughlyIn(duration);
  }
  return l10n.usuallyIn(duration);
}
