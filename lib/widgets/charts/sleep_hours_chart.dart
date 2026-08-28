import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../utils/date_utils.dart';
import 'chart_day_value.dart';
import 'day_bar_touch.dart';

class SleepHoursChart extends StatelessWidget {
  const SleepHoursChart({
    super.key,
    required this.points,
    this.emptyLabel = 'No sleep data to chart.',
    this.onDaySelected,
    this.selectedDay,
  });

  final List<ChartDayValue> points;
  final String emptyLabel;
  final ValueChanged<DateTime>? onDaySelected;
  final DateTime? selectedDay;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(height: 220, child: Center(child: Text(emptyLabel)));
    }

    final colorScheme = Theme.of(context).colorScheme;
    final origin = startOfLocalDay(points.first.day);
    var maxY = points.map((p) => p.value).reduce(math.max);
    if (maxY <= 0) {
      maxY = 1;
    } else {
      maxY *= 1.15;
    }
    final groups = [
      for (final point in points)
        BarChartGroupData(
          x: startOfLocalDay(point.day).difference(origin).inDays,
          barRods: [
            BarChartRodData(
              toY: point.value,
              color: dayBarColor(
                base: colorScheme.primary,
                point: point,
                selectedDay: selectedDay,
              ),
              width: _barWidth(points.length),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              backDrawRodData: dayBarHitTarget(maxY),
            ),
          ],
        ),
    ];

    final gridColor = colorScheme.onSurface.withValues(alpha: 0.2);
    final titleStyle = TextStyle(fontSize: 10, color: colorScheme.onSurface);
    final dateFormat = DateFormat.Md(
      Localizations.localeOf(context).toString(),
    );
    final bottomInterval = points.length > 10 ? 2.0 : 1.0;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          barGroups: groups,
          barTouchData: dayBarTouchData(
            points: points,
            onDaySelected: onDaySelected,
          ),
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
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final label = (value - value.round()).abs() < 0.05
                      ? value.round().toString()
                      : value.toStringAsFixed(1);
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(label, style: titleStyle),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: bottomInterval,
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
        ),
      ),
    );
  }
}

double _barWidth(int count) {
  if (count <= 7) return 16;
  if (count <= 14) return 12;
  return 8;
}
