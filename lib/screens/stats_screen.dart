import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/period_stats.dart';
import '../models/weight_entry.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/weight_provider.dart';
import '../utils/duration_format.dart';
import '../widgets/charts/baby_weight_chart.dart';
import '../widgets/charts/chart_day_value.dart';
import '../widgets/charts/feeding_count_chart.dart';
import '../widgets/charts/mother_weight_chart.dart';
import '../widgets/charts/sleep_hours_chart.dart';
import '../widgets/day_entries_sheet.dart';
import '../widgets/empty_state.dart';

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
    final weights = ref.watch(weightListProvider);
    final hasBirthDate = ref.watch(babyProfileProvider) != null;
    final babyWeights = [
      for (final entry in weights)
        if (entry.subject == WeightSubject.baby) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final motherWeights = [
      for (final entry in weights)
        if (entry.subject == WeightSubject.mother) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final titleStyle = Theme.of(context).textTheme.titleLarge;
    final hasData =
        stats.feedingCount > 0 ||
        stats.sleepTotal > Duration.zero ||
        stats.diaperCount > 0 ||
        stats.waterMl > 0 ||
        stats.motherSleepTotal > Duration.zero ||
        babyWeights.isNotEmpty ||
        motherWeights.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stats)),
      body: RefreshIndicator(
        onRefresh: () => Future<void>.delayed(const Duration(milliseconds: 400)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<StatsPeriod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: StatsPeriod.day,
                  label: Text(l10n.daily),
                ),
                ButtonSegment(
                  value: StatsPeriod.week,
                  label: Text(l10n.weekly),
                ),
                ButtonSegment(
                  value: StatsPeriod.month,
                  label: Text(l10n.monthly),
                ),
              ],
              selected: {period},
              onSelectionChanged: (next) {
                if (next.isEmpty) return;
                ref.read(statsPeriodProvider.notifier).setPeriod(next.single);
              },
            ),
            const SizedBox(height: 24),
            if (!hasData)
              SizedBox(
                height: 280,
                child: EmptyState(
                  icon: Icons.bar_chart,
                  message: l10n.emptyStatsHint,
                ),
              )
            else ...[
              Text(l10n.periodTotals, style: titleStyle),
              const SizedBox(height: 8),
              _MetricRow(
                label: l10n.feedings,
                value: '${stats.feedingCount}',
              ),
              _MetricRow(
                label: l10n.sleep,
                value: formatHoursMinutes(stats.sleepTotal),
              ),
              _MetricRow(
                label: l10n.motherSleep,
                value: formatHoursMinutes(stats.motherSleepTotal),
              ),
              _MetricRow(
                label: l10n.diapers,
                value: '${stats.diaperCount}',
              ),
              _MetricRow(
                label: l10n.water,
                value: l10n.milliliters(stats.waterMl),
              ),
              const SizedBox(height: 24),
              Text(l10n.periodAverages, style: titleStyle),
              const SizedBox(height: 8),
              _MetricRow(
                label: l10n.averageSleepDuration,
                value: formatHoursMinutes(stats.avgSleepDuration),
              ),
              _MetricRow(
                label: l10n.averageMotherSleepDuration,
                value: formatHoursMinutes(stats.avgMotherSleepDuration),
              ),
              _MetricRow(
                label: l10n.averageFeedingInterval,
                value: formatHoursMinutes(stats.avgFeedingInterval),
              ),
              _MetricRow(
                label: l10n.medianFeedingInterval,
                value: formatHoursMinutes(stats.medianFeedingInterval),
              ),
              const SizedBox(height: 24),
              Text(l10n.weight, style: titleStyle),
              const SizedBox(height: 8),
              if (!hasBirthDate) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.growthNeedsBirthDate),
                    onTap: () => context.push('/baby'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              _MetricRow(
                label: l10n.overallGain,
                value: _formatGain(l10n, stats.babyGainGPerDay),
              ),
              _MetricRow(
                label: l10n.weeklyGain,
                value: stats.babyGainGPerWeek == null
                    ? l10n.emDash
                    : l10n.gramsPerWeek(
                        stats.babyGainGPerWeek!.toStringAsFixed(1),
                      ),
              ),
              _MetricRow(
                label: l10n.trendLabel,
                value: _trendLabel(l10n, stats.babyTrend),
              ),
              _MetricRow(
                label: l10n.motherWeight,
                value: stats.motherDeltaKg == null
                    ? l10n.emDash
                    : l10n.motherDelta(
                        stats.motherDeltaKg!.toStringAsFixed(2),
                      ),
              ),
              const SizedBox(height: 24),
              Text(l10n.babyWeightChart, style: titleStyle),
              const SizedBox(height: 8),
              BabyWeightChart(
                entries: babyWeights,
                emptyLabel: l10n.noBabyWeightChart,
              ),
              const SizedBox(height: 24),
              Text(l10n.sleepHoursChart, style: titleStyle),
              const SizedBox(height: 8),
              SleepHoursChart(
                points: _toChartDays(stats.sleepHoursByDay),
                emptyLabel: l10n.emptyChartHint,
                selectedDay: _selectedDay,
                onDaySelected: _openDay,
              ),
              const SizedBox(height: 24),
              Text(l10n.motherSleepHoursChart, style: titleStyle),
              const SizedBox(height: 8),
              SleepHoursChart(
                points: _toChartDays(stats.motherSleepHoursByDay),
                emptyLabel: l10n.emptyChartHint,
                selectedDay: _selectedDay,
                onDaySelected: _openDay,
              ),
              const SizedBox(height: 24),
              Text(l10n.feedingCountChart, style: titleStyle),
              const SizedBox(height: 8),
              FeedingCountChart(
                points: _toChartDays(stats.feedingCountByDay),
                emptyLabel: l10n.emptyChartHint,
                selectedDay: _selectedDay,
                onDaySelected: _openDay,
              ),
              const SizedBox(height: 24),
              Text(l10n.motherWeightChart, style: titleStyle),
              const SizedBox(height: 8),
              MotherWeightChart(
                entries: motherWeights,
                emptyLabel: l10n.emptyChartHint,
              ),
            ],
          ],
        ),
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

String _formatGain(AppLocalizations l10n, double? gramsPerDay) {
  if (gramsPerDay == null) return l10n.emDash;
  return l10n.gramsPerDay(gramsPerDay.toStringAsFixed(1));
}

String _trendLabel(AppLocalizations l10n, WeightTrend trend) {
  return switch (trend) {
    WeightTrend.rising => l10n.trendRising,
    WeightTrend.falling => l10n.trendFalling,
    WeightTrend.stable => l10n.trendStable,
    WeightTrend.unknown => l10n.trendUnknown,
  };
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
