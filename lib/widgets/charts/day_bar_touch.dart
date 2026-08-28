import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../utils/date_utils.dart';
import 'chart_day_value.dart';

BarTouchData dayBarTouchData({
  required List<ChartDayValue> points,
  ValueChanged<DateTime>? onDaySelected,
}) {
  return BarTouchData(
    enabled: onDaySelected != null,
    handleBuiltInTouches: false,
    allowTouchBarBackDraw: true,
    touchExtraThreshold: const EdgeInsets.fromLTRB(10, 48, 10, 20),
    touchCallback: (event, response) {
      if (onDaySelected == null) return;
      if (event is! FlTapDownEvent) return;
      final index = response?.spot?.touchedBarGroupIndex;
      if (index == null || index < 0 || index >= points.length) return;
      onDaySelected(startOfLocalDay(points[index].day));
    },
  );
}

Color dayBarColor({
  required Color base,
  required ChartDayValue point,
  DateTime? selectedDay,
}) {
  if (selectedDay == null) return base;
  if (isSameLocalDay(point.day, selectedDay)) return base;
  return base.withValues(alpha: 0.35);
}

BackgroundBarChartRodData dayBarHitTarget(double maxY) {
  return BackgroundBarChartRodData(
    show: true,
    fromY: 0,
    toY: maxY,
    color: const Color(0x00000000),
  );
}
