import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/date_utils.dart';
import '../../utils/weekday_letter.dart';
import 'bar_value_label.dart';
import 'chart_day_value.dart';
import 'day_bar_touch.dart';

class FeedingCountChart extends StatelessWidget {
  const FeedingCountChart({
    super.key,
    required this.points,
    this.emptyLabel = 'No feeding data to chart.',
    this.onDaySelected,
    this.selectedDay,
    this.height = 140,
  });

  final List<ChartDayValue> points;
  final String emptyLabel;
  final ValueChanged<DateTime>? onDaySelected;
  final DateTime? selectedDay;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(child: Text(emptyLabel)),
      );
    }

    final languageCode = Localizations.localeOf(context).languageCode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark
        ? AppColors.accent.withValues(alpha: 0.75)
        : Theme.of(context).colorScheme.tertiary;
    final labelColor = dark
        ? AppColors.accent
        : Theme.of(context).colorScheme.onSurface;
    final fontSize = barValueFontSize(points.length);
    final maxY = barChartMaxY(points.map((p) => p.value), chartHeight: height);
    final groups = [
      for (var i = 0; i < points.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: points[i].value,
              color: dayBarColor(
                base: accent,
                point: points[i],
                selectedDay: selectedDay,
              ),
              width: _barWidth(points.length),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
              backDrawRodData: dayBarHitTarget(maxY),
              label: barValueRodLabel(
                text: formatChartCount(points[i].value),
                color: labelColor,
                selected:
                    selectedDay != null &&
                    isSameLocalDay(points[i].day, selectedDay!),
                fontSize: fontSize,
              ),
            ),
          ],
        ),
    ];

    return SizedBox(
      height: height,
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
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: points.length > 14 ? 2 : 1,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if ((value - index).abs() > 0.05) {
                    return const SizedBox.shrink();
                  }
                  if (index < 0 || index >= points.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 4,
                    child: Text(
                      weekdayLetter(
                        startOfLocalDay(points[index].day),
                        languageCode: languageCode,
                      ),
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.4,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.muted
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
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
  if (count <= 7) return 12;
  if (count <= 14) return 7;
  return 4;
}
