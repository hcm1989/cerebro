import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/period_stats.dart';
import '../providers/stats_provider.dart';
import '../theme/app_colors.dart';
import '../utils/duration_format.dart';
import '../widgets/charts/chart_day_value.dart';
import '../widgets/charts/feeding_count_chart.dart';
import '../widgets/charts/sleep_hours_chart.dart';
import '../widgets/compact_ui.dart';
import '../widgets/cue_vs_sleep_card.dart';
import '../widgets/day_entries_sheet.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  DateTime? _selectedDay;
  var _sheetOpen = false;

  Future<void> _openDay(DateTime day) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    setState(() => _selectedDay = day);
    await showDayEntriesSheet(context: context, day: day);
    if (!mounted) return;
    setState(() {
      _selectedDay = null;
      _sheetOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(statsPeriodProvider);
    final stats = ref.watch(periodStatsProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sleepPoints = _toChartDays(stats.sleepHoursByDay);
    final feedingPoints = _toChartDays(stats.feedingCountByDay);
    final hasChart =
        sleepPoints.any((p) => p.value > 0) ||
        feedingPoints.any((p) => p.value > 0) ||
        stats.feedingCount > 0 ||
        stats.sleepTotal > Duration.zero ||
        stats.diaperCount > 0 ||
        stats.waterMl > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.stats,
          style: const TextStyle(
            letterSpacing: 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (period == StatsPeriod.week)
            TextButton(
              onPressed: () => context.push('/weekly-report'),
              child: Text(l10n.report),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SegmentedButton<StatsPeriod>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: StatsPeriod.day,
                label: Text(l10n.periodDay),
              ),
              ButtonSegment(
                value: StatsPeriod.week,
                label: Text(l10n.periodWeek),
              ),
              ButtonSegment(
                value: StatsPeriod.month,
                label: Text(l10n.periodMonth),
              ),
            ],
            selected: {period},
            onSelectionChanged: (next) {
              if (next.isEmpty) return;
              ref.read(statsPeriodProvider.notifier).setPeriod(next.single);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricChip(
                  value: '${stats.feedingCount}',
                  label: l10n.feedings,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricChip(
                  value: formatHoursMinutes(stats.sleepTotal),
                  label: l10n.sleep,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: MetricChip(
                  value: '${stats.diaperCount}',
                  label: l10n.diapers,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricChip(value: '${stats.waterMl}', label: l10n.water),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const CueVsSleepCard(style: TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          if (!hasChart)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(
                l10n.noData,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: dark
                      ? AppColors.muted
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            _ChartHeading(title: l10n.sleep, subtitle: l10n.sleepChartSubtitle),
            SleepHoursChart(
              points: sleepPoints,
              emptyLabel: l10n.noData,
              selectedDay: _selectedDay,
              onDaySelected: _openDay,
              height: 216,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tapBarHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.15,
                color: dark
                    ? AppColors.muted
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _ChartHeading(
              title: l10n.feedings,
              subtitle: l10n.feedingChartSubtitle,
            ),
            FeedingCountChart(
              points: feedingPoints,
              emptyLabel: l10n.noData,
              selectedDay: _selectedDay,
              onDaySelected: _openDay,
              height: 144,
            ),
          ],
        ],
      ),
    );
  }
}

List<ChartDayValue> _toChartDays(List<DailyMetric> metrics) {
  return [
    for (final metric in metrics)
      ChartDayValue(day: metric.day, value: metric.value),
  ];
}

class _ChartHeading extends StatelessWidget {
  const _ChartHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: dark
                  ? AppColors.onSurface
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.15,
              color: dark
                  ? AppColors.muted
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
