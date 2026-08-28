import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/daily_summary.dart';
import '../utils/duration_format.dart';

class DailySummaryCard extends StatelessWidget {
  const DailySummaryCard({
    super.key,
    required this.summary,
    this.title,
  });

  final DailySummary summary;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final heading = title ?? l10n.today;
    final empty =
        summary.feedingCount == 0 &&
        summary.sleep == Duration.zero &&
        summary.diaperCount == 0 &&
        summary.waterMl == 0;
    final showEmptyHint = empty && title == null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: theme.textTheme.titleLarge),
            if (showEmptyHint)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Text(
                  l10n.nothingLoggedYet,
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              const SizedBox(height: 12),
            _SummaryRow(
              icon: Icons.restaurant,
              label: l10n.feedings,
              value: '${summary.feedingCount}',
            ),
            _SummaryRow(
              icon: Icons.bedtime,
              label: l10n.sleep,
              value: formatHoursMinutes(summary.sleep),
            ),
            _SummaryRow(
              icon: Icons.baby_changing_station,
              label: l10n.diapers,
              value: '${summary.diaperCount}',
            ),
            _SummaryRow(
              icon: Icons.water_drop,
              label: l10n.water,
              value: l10n.milliliters(summary.waterMl),
            ),
            if (summary.latestBabyKg != null)
              _SummaryRow(
                icon: Icons.monitor_weight,
                label: l10n.baby,
                value: l10n.kilograms(
                  summary.latestBabyKg!.toStringAsFixed(2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: textTheme.bodyLarge)),
          Text(value, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
