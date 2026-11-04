import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/daily_summary.dart';
import '../utils/duration_format.dart';
import 'compact_ui.dart';

class DailySummaryCard extends StatelessWidget {
  const DailySummaryCard({super.key, required this.summary});

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feeding = _feedingChips(l10n);
    final rest = <Widget>[
      if (!summary.hasFeedingSplit)
        MetricChip(value: '${summary.feedingCount}', label: l10n.feedings),
      MetricChip(value: formatSummarySleep(summary.sleep), label: l10n.sleep),
      MetricChip(value: '${summary.diaperCount}', label: l10n.diapers),
      MetricChip(value: '${summary.waterMl}', label: l10n.water),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (feeding.isNotEmpty) ...[
          _equalRow(feeding),
          const SizedBox(height: 8),
        ],
        _equalRow(rest),
      ],
    );
  }

  List<Widget> _feedingChips(AppLocalizations l10n) {
    return [
      if (summary.breastCount > 0)
        MetricChip(
          value: _countDetail(
            summary.breastCount,
            l10n.minutesValue(summary.breastMinutes),
          ),
          label: l10n.breast,
        ),
      if (summary.bottleCount > 0)
        MetricChip(
          value: _countDetail(
            summary.bottleCount,
            l10n.milliliters(summary.bottleMl),
          ),
          label: l10n.bottle,
        ),
      if (summary.soupCount > 0)
        MetricChip(
          value: summary.soupMl > 0
              ? _countDetail(
                  summary.soupCount,
                  l10n.milliliters(summary.soupMl),
                )
              : '${summary.soupCount}',
          label: l10n.soup,
        ),
      if (summary.fruitCount > 0)
        MetricChip(
          value: summary.fruitPieces > 0
              ? _countDetail(
                  summary.fruitCount,
                  l10n.fruitPieces(summary.fruitPieces),
                )
              : '${summary.fruitCount}',
          label: l10n.fruit,
        ),
      if (summary.solidCount > 0)
        MetricChip(value: '${summary.solidCount}', label: l10n.solids),
    ];
  }

  static String _countDetail(int count, String detail) => '$count · $detail';
}

Widget _equalRow(List<Widget> children) {
  return IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: children[i]),
        ],
      ],
    ),
  );
}
