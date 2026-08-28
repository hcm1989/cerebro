import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/next_event_prediction.dart';
import '../providers/prediction_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/duration_format.dart';

class PredictionCard extends ConsumerWidget {
  const PredictionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final predictions = ref.watch(predictionProvider);
    final nightMode = ref.watch(themeSettingsProvider).nightMode;
    final padding = nightMode ? 20.0 : 16.0;
    final usedBand =
        predictions.feeding.usedAgeBand || predictions.sleep.usedAgeBand;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PredictionRow(
              icon: Icons.restaurant,
              isFeeding: true,
              prediction: predictions.feeding,
            ),
            SizedBox(height: nightMode ? 16 : 12),
            _PredictionRow(
              icon: Icons.bedtime,
              isFeeding: false,
              prediction: predictions.sleep,
            ),
            if (usedBand) ...[
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context).notMedicalAdvice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PredictionRow extends StatelessWidget {
  const _PredictionRow({
    required this.icon,
    required this.isFeeding,
    required this.prediction,
  });

  final IconData icon;
  final bool isFeeding;
  final NextEventPrediction prediction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final phraseStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 18,
      height: 1.3,
    );
    final contextStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.3,
    );
    final overdue = _isOverdue(prediction);
    final hasEstimate = prediction.hasEstimate;
    final title = hasEstimate && overdue
        ? (isFeeding ? l10n.overdueFeeding : l10n.overdueSleep)
        : (isFeeding ? l10n.nextFeeding : l10n.nextSleep);
    final extraLines = _detailLines(context, l10n, prediction, overdue);
    final contextLines = _contextLines(l10n, prediction, isFeeding);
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
              Text(_phrase(l10n, prediction, overdue), style: phraseStyle),
              for (final line in extraLines) ...[
                const SizedBox(height: 4),
                Text(line, style: phraseStyle),
              ],
              for (final line in contextLines) ...[
                const SizedBox(height: 4),
                Text(line, style: contextStyle),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

bool _isOverdue(NextEventPrediction prediction) {
  if (!prediction.hasEstimate) return false;
  final fromNow = prediction.fromNow;
  if (fromNow != null && fromNow.isNegative) return true;
  final estimatedAt = prediction.estimatedAt;
  if (estimatedAt == null) return false;
  return estimatedAt.toLocal().isBefore(DateTime.now().toLocal());
}

String _phrase(
  AppLocalizations l10n,
  NextEventPrediction prediction,
  bool overdue,
) {
  if (!prediction.hasEstimate) {
    return l10n.notEnoughData;
  }
  if (overdue) {
    final lateBy = (prediction.fromNow ?? Duration.zero).abs();
    return l10n.overdueAbout(formatHoursMinutes(lateBy));
  }
  final duration = formatHoursMinutes(prediction.fromNow ?? Duration.zero);
  return l10n.inAbout(duration);
}

List<String> _detailLines(
  BuildContext context,
  AppLocalizations l10n,
  NextEventPrediction prediction,
  bool overdue,
) {
  if (!prediction.hasEstimate) return const [];
  final estimatedAt = prediction.estimatedAt;
  if (estimatedAt == null) return const [];
  final time = _hm(context, estimatedAt);
  if (overdue) {
    final lines = <String>[l10n.expectedAtTime(time)];
    final nextCycleAt = prediction.nextCycleAt;
    if (nextCycleAt != null &&
        nextCycleAt.toLocal().isAfter(DateTime.now().toLocal())) {
      lines.add(l10n.nextCycleAround(_hm(context, nextCycleAt)));
    }
    return lines;
  }
  return [l10n.aroundTime(time)];
}

List<String> _contextLines(
  AppLocalizations l10n,
  NextEventPrediction prediction,
  bool isFeeding,
) {
  if (!prediction.hasEstimate) return const [];
  final lines = <String>[];
  final baby = prediction.babyInterval;
  if (baby != null && baby > Duration.zero) {
    lines.add(l10n.babyThisPattern(formatHoursMinutes(baby)));
  }
  final band = prediction.ageBandInterval;
  if (band != null && band > Duration.zero) {
    lines.add(l10n.typicalForAge(formatHoursMinutes(band)));
  }
  if (!isFeeding) {
    final daily = prediction.ageBandDailySleep;
    if (daily != null && daily > Duration.zero) {
      lines.add(l10n.typicalDailySleep(formatHoursMinutes(daily)));
    }
  }
  return lines;
}

String _hm(BuildContext context, DateTime at) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.Hm(locale).format(at.toLocal());
}
