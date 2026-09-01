import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/daily_summary.dart';
import '../utils/duration_format.dart';
import 'compact_ui.dart';

class DailySummaryCard extends StatelessWidget {
  const DailySummaryCard({
    super.key,
    required this.summary,
  });

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: MetricChip(
            value: '${summary.feedingCount}',
            label: l10n.feedings,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: MetricChip(
            value: formatHoursMinutes(summary.sleep),
            label: l10n.sleep,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: MetricChip(
            value: '${summary.diaperCount}',
            label: l10n.diapers,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: MetricChip(
            value: '${summary.waterMl}',
            label: l10n.water,
          ),
        ),
      ],
    );
  }
}
