import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/next_event_prediction.dart';
import '../providers/prediction_provider.dart';
import '../theme/app_colors.dart';
import '../utils/duration_format.dart';

class NextSleepStatusCard extends ConsumerWidget {
  const NextSleepStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prediction = ref.watch(predictionProvider).sleep;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overdue = _isOverdue(prediction);
    final status = _statusText(context, l10n, prediction, overdue);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go('/stats'),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dark
                  ? AppColors.border
                  : Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
            ),
            color: dark
                ? AppColors.surface
                : Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  Icon(
                    Icons.nightlight_round,
                    size: 20,
                    color: dark
                        ? AppColors.accent
                        : Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.nextSleep,
                            style: TextStyle(
                              fontSize: 14,
                              letterSpacing: 0.15,
                              fontWeight: FontWeight.w600,
                              color: dark
                                  ? AppColors.onSurface
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' · $status',
                            style: TextStyle(
                              fontSize: 14,
                              letterSpacing: 0.1,
                              fontWeight: FontWeight.w400,
                              color: dark
                                  ? AppColors.muted
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: dark
                        ? AppColors.muted
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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

String _statusText(
  BuildContext context,
  AppLocalizations l10n,
  NextEventPrediction prediction,
  bool overdue,
) {
  if (!prediction.hasEstimate) return l10n.notEnoughData;
  if (overdue) {
    final estimatedAt = prediction.estimatedAt;
    if (estimatedAt == null) return l10n.notEnoughData;
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale).format(estimatedAt.toLocal());
    return l10n.sleepStatusLate(time);
  }
  return l10n.inAbout(formatHoursMinutes(prediction.fromNow ?? Duration.zero));
}
