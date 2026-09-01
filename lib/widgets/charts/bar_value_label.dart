import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const double kBarValueFontSize = 10;
const double kBarValueFontSizeWeekly = 11;
const double kBarBottomTitlesSize = 22;
const double kBarValueLabelHeadroomPx = 22;
const Offset kBarValueLabelOffset = Offset(0, 6);

/// Short sleep duration for bar tops: `2h`, `45m`, `1h20`. Empty when zero.
String formatChartSleepHours(double hours) {
  if (hours <= 0) return '';
  final totalMinutes = (hours * 60).round();
  if (totalMinutes <= 0) return '';
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h$m';
}

/// Integer count for bar tops. Empty when zero so empty days stay quiet.
String formatChartCount(double value) {
  if (value <= 0) return '';
  return value.round().toString();
}

double barValueFontSize(int pointCount) {
  return pointCount <= 7 ? kBarValueFontSizeWeekly : kBarValueFontSize;
}

/// Leaves room above the tallest bar so the value label is not clipped.
double barChartMaxY(Iterable<double> values, {required double chartHeight}) {
  var maxValue = 0.0;
  for (final v in values) {
    if (v > maxValue) maxValue = v;
  }
  if (maxValue <= 0) return 1;
  final usable = math.max(chartHeight - kBarBottomTitlesSize, 1.0);
  final ratio =
      usable / math.max(usable - kBarValueLabelHeadroomPx, usable * 0.5);
  return maxValue * math.max(ratio, 1.18);
}

BarChartRodLabel barValueRodLabel({
  required String text,
  required Color color,
  required bool selected,
  double fontSize = kBarValueFontSize,
}) {
  if (text.isEmpty) {
    return const BarChartRodLabel(show: false);
  }
  return BarChartRodLabel(
    show: true,
    text: text,
    offset: kBarValueLabelOffset,
    style: TextStyle(
      fontSize: fontSize,
      height: 1,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      color: color,
    ),
  );
}
