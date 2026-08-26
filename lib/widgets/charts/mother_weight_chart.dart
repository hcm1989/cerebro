import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/weight_entry.dart';
import '../../utils/date_utils.dart';

class MotherWeightChart extends StatelessWidget {
  const MotherWeightChart({
    super.key,
    required this.entries,
    this.emptyLabel = 'No mother weight data to chart.',
  });

  final List<WeightEntry> entries;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return SizedBox(height: 220, child: Center(child: Text(emptyLabel)));
    }

    final origin = startOfLocalDay(entries.first.date);
    final spots = [
      for (final entry in entries)
        FlSpot(
          startOfLocalDay(entry.date).difference(origin).inDays.toDouble(),
          entry.kg,
        ),
    ];

    var minX = spots.first.x;
    var maxX = spots.last.x;
    if (maxX <= minX) {
      minX -= 0.5;
      maxX += 0.5;
    }

    var minY = spots.map((s) => s.y).reduce(math.min);
    var maxY = spots.map((s) => s.y).reduce(math.max);
    final yPad = math.max((maxY - minY) * 0.15, 0.05);
    minY -= yPad;
    maxY += yPad;

    final colorScheme = Theme.of(context).colorScheme;
    final color = colorScheme.tertiary;
    final gridColor = colorScheme.onSurface.withValues(alpha: 0.2);
    final titleStyle = TextStyle(fontSize: 10, color: colorScheme.onSurface);
    final dateFormat = DateFormat.Md(
      Localizations.localeOf(context).toString(),
    );

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: gridColor, strokeWidth: 1),
            getDrawingVerticalLine: (_) =>
                FlLine(color: gridColor, strokeWidth: 1),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: gridColor),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(value.toStringAsFixed(1), style: titleStyle),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final days = value.round();
                  if ((value - days).abs() > 0.05) {
                    return const SizedBox.shrink();
                  }
                  final date = origin.add(Duration(days: days));
                  return SideTitleWidget(
                    meta: meta,
                    space: 4,
                    child: Text(dateFormat.format(date), style: titleStyle),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: false,
              color: color,
              barWidth: 3,
              dotData: const FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}
