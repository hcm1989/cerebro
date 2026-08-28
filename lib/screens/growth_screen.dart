import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/baby_profile.dart';
import '../models/height_entry.dart';
import '../models/weight_entry.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/height_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/weight_provider.dart';
import '../utils/baby_age.dart';
import '../utils/percentiles.dart';
import '../utils/stats_calculator.dart';
import '../widgets/charts/baby_height_chart.dart';
import '../widgets/charts/baby_weight_chart.dart';
import '../widgets/empty_state.dart';
import '../widgets/large_action_button.dart';

class GrowthScreen extends ConsumerWidget {
  const GrowthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final profile = ref.watch(babyProfileProvider);
    final weights = ref.watch(weightListProvider);
    final heights = ref.watch(heightListProvider);
    final babyWeights = [
      for (final entry in weights)
        if (entry.subject == WeightSubject.baby) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final heightChrono = [...heights]..sort((a, b) => a.date.compareTo(b.date));
    final gainDay = StatsCalculator.babyWeightGainGramsPerDay(babyWeights);
    final gainWeek = StatsCalculator.babyWeightGainGramsPerWeek(babyWeights);
    final titleStyle = Theme.of(context).textTheme.titleLarge;
    final dateFormat = DateFormat.yMMMd(locale);
    final empty = babyWeights.isEmpty && heights.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.growth)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (profile == null) ...[
            Card(
              child: ListTile(
                minTileHeight: minTileHeight,
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.defineBirthDate),
                subtitle: Text(l10n.growthNeedsBirthDate),
                onTap: () => context.push('/baby'),
              ),
            ),
            const SizedBox(height: 12),
            LargeActionButton(
              icon: Icons.child_care,
              label: l10n.defineBirthDate,
              onPressed: () => context.push('/baby'),
            ),
            const SizedBox(height: 24),
          ],
          if (empty)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: SizedBox(
                height: 160,
                child: EmptyState(
                  icon: Icons.straighten,
                  message: l10n.emptyGrowth,
                ),
              ),
            ),
          Text(l10n.weight, style: titleStyle),
          const SizedBox(height: 8),
          _MetricRow(
            label: l10n.overallGain,
            value: gainDay == null
                ? l10n.emDash
                : l10n.gramsPerDay(gainDay.toStringAsFixed(1)),
          ),
          _MetricRow(
            label: l10n.weeklyGain,
            value: gainWeek == null
                ? l10n.emDash
                : l10n.gramsPerWeek(gainWeek.toStringAsFixed(1)),
          ),
          if (profile != null && babyWeights.isNotEmpty)
            _MetricRow(
              label: l10n.percentile,
              value: _weightPercentileLabel(
                l10n,
                profile,
                babyWeights.last,
              ),
            ),
          const SizedBox(height: 16),
          Text(l10n.babyWeightChart, style: titleStyle),
          const SizedBox(height: 8),
          BabyWeightChart(
            entries: babyWeights,
            emptyLabel: l10n.noBabyWeightChart,
          ),
          const SizedBox(height: 24),
          Text(l10n.height, style: titleStyle),
          const SizedBox(height: 8),
          if (profile != null && heightChrono.isNotEmpty)
            _MetricRow(
              label: l10n.percentile,
              value: _heightPercentileLabel(
                l10n,
                profile,
                heightChrono.last,
              ),
            ),
          const SizedBox(height: 8),
          BabyHeightChart(
            entries: heightChrono,
            emptyLabel: l10n.emptyChartHint,
          ),
          const SizedBox(height: 24),
          Text(l10n.weight, style: titleStyle),
          const SizedBox(height: 8),
          if (babyWeights.isEmpty)
            Text(l10n.noBabyWeightChart)
          else
            for (final entry in babyWeights.reversed)
              _MeasurementTile(
                minTileHeight: minTileHeight,
                title: l10n.kilograms(_decimalText(entry.kg)),
                subtitle: dateFormat.format(entry.date),
                trailing: profile == null
                    ? null
                    : _weightPercentileLabel(l10n, profile, entry),
                onTap: () => context.push('/weight?id=${entry.id}'),
              ),
          const SizedBox(height: 24),
          Text(l10n.height, style: titleStyle),
          const SizedBox(height: 8),
          if (heights.isEmpty)
            Text(l10n.emptyGrowth)
          else
            for (final entry in heights)
              _MeasurementTile(
                minTileHeight: minTileHeight,
                title: l10n.centimetres(_decimalText(entry.cm)),
                subtitle: dateFormat.format(entry.date),
                trailing: profile == null
                    ? null
                    : _heightPercentileLabel(l10n, profile, entry),
                onTap: () => context.push('/height?id=${entry.id}'),
              ),
          if (profile != null) ...[
            const SizedBox(height: 24),
            Text(l10n.percentile, style: titleStyle),
            const SizedBox(height: 4),
            Text(
              _sexCaption(l10n, profile.sex),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            _PercentileTable(
              title: '${l10n.weight} (kg)',
              rows: HeightPercentiles.weightTable(profile.sex),
            ),
            const SizedBox(height: 16),
            _PercentileTable(
              title: '${l10n.height} (cm)',
              rows: HeightPercentiles.heightTable(profile.sex),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.notMedicalAdvice,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 32),
          LargeActionButton(
            icon: Icons.straighten,
            label: l10n.height,
            onPressed: () => context.push('/height'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.monitor_weight,
            label: l10n.weight,
            onPressed: () => context.push('/weight'),
          ),
        ],
      ),
    );
  }
}

class _MeasurementTile extends StatelessWidget {
  const _MeasurementTile({
    required this.minTileHeight,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final double minTileHeight;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: trailing == null ? null : Text(trailing!),
      onTap: onTap,
    );
  }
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

class _PercentileTable extends StatelessWidget {
  const _PercentileTable({
    required this.title,
    required this.rows,
  });

  final String title;
  final List<PercentileBand> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 44,
            dataRowMinHeight: 40,
            dataRowMaxHeight: 48,
            columns: [
              DataColumn(label: Text(l10n.ageLabel)),
              const DataColumn(label: Text('P3')),
              const DataColumn(label: Text('P50')),
              const DataColumn(label: Text('P97')),
            ],
            rows: [
              for (final row in rows)
                DataRow(
                  cells: [
                    DataCell(Text(l10n.monthsCount(row.ageMonths))),
                    DataCell(Text(_decimalText(row.p3))),
                    DataCell(Text(_decimalText(row.p50))),
                    DataCell(Text(_decimalText(row.p97))),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

int _ageMonthsAt(BabyProfile profile, DateTime date) {
  return BabyAge.compute(profile, now: date).calendarMonths;
}

String _weightPercentileLabel(
  AppLocalizations l10n,
  BabyProfile profile,
  WeightEntry entry,
) {
  final point = lookupWeight(
    profile.sex,
    _ageMonthsAt(profile, entry.date),
    entry.kg,
  );
  return point?.label ?? l10n.emDash;
}

String _heightPercentileLabel(
  AppLocalizations l10n,
  BabyProfile profile,
  HeightEntry entry,
) {
  final point = lookupHeight(
    profile.sex,
    _ageMonthsAt(profile, entry.date),
    entry.cm,
  );
  return point?.label ?? l10n.emDash;
}

String _sexCaption(AppLocalizations l10n, BabySex sex) {
  return switch (sex) {
    BabySex.male => l10n.sexMale,
    BabySex.female => l10n.sexFemale,
    BabySex.unspecified => l10n.sexUnspecified,
  };
}

String _decimalText(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  final text = value.toStringAsFixed(1);
  if (text.endsWith('.0')) {
    return text.substring(0, text.length - 2);
  }
  return text;
}


