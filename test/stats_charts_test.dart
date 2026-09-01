import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/models/period_stats.dart';
import 'package:cerebro/providers/stats_provider.dart';
import 'package:cerebro/screens/stats_screen.dart';
import 'package:cerebro/theme/app_theme.dart';
import 'package:cerebro/widgets/charts/bar_value_label.dart';
import 'package:cerebro/widgets/charts/chart_day_value.dart';
import 'package:cerebro/widgets/charts/feeding_count_chart.dart';
import 'package:cerebro/widgets/charts/sleep_hours_chart.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime(2026, 8, 24);

  List<ChartDayValue> weekPoints(List<double> values) {
    return [
      for (var i = 0; i < values.length; i++)
        ChartDayValue(
          day: monday.add(Duration(days: i)),
          value: values[i],
        ),
    ];
  }

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.dark,
      locale: const Locale('pt', 'PT'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('formatChartSleepHours', () {
    test('uses short form and hides zero', () {
      expect(formatChartSleepHours(0), '');
      expect(formatChartSleepHours(-1), '');
      expect(formatChartSleepHours(2), '2h');
      expect(formatChartSleepHours(0.75), '45m');
      expect(formatChartSleepHours(1 + 20 / 60), '1h20');
      expect(formatChartSleepHours(2.5), '2h30');
    });
  });

  group('formatChartCount', () {
    test('integer count, hides zero', () {
      expect(formatChartCount(0), '');
      expect(formatChartCount(8), '8');
      expect(formatChartCount(8.2), '8');
    });
  });

  test('barChartMaxY leaves headroom above the tallest value', () {
    final maxY = barChartMaxY(const [2.0, 8.0, 0.0], chartHeight: 200);
    expect(maxY, greaterThan(8.0));
  });

  testWidgets('weekly sleep chart labels every non-zero bar on a 360px phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final points = weekPoints([2, 0.75, 1 + 20 / 60, 0, 3, 1, 0]);
    final selected = points[4].day;

    await tester.pumpWidget(
      wrap(SleepHoursChart(points: points, selectedDay: selected, height: 216)),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.maxY, greaterThan(3));
    expect(chart.data.barGroups, hasLength(7));

    final expected = ['2h', '45m', '1h20', '', '3h', '1h', ''];
    for (var i = 0; i < points.length; i++) {
      final label = chart.data.barGroups[i].barRods.single.label;
      if (expected[i].isEmpty) {
        expect(label.show, isFalse, reason: 'day $i should hide zero');
      } else {
        expect(label.show, isTrue, reason: 'day $i should show ${expected[i]}');
        expect(label.text, expected[i]);
        expect(label.style?.fontSize, 11);
        expect(
          label.style?.fontWeight,
          i == 4 ? FontWeight.w700 : FontWeight.w500,
        );
      }
    }

    expect(find.text('S'), findsWidgets);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('Q'), findsWidgets);
    expect(find.text('D'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'weekly feeding chart labels every non-zero bar on a 360px phone',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final points = weekPoints([8, 0, 6, 10, 3, 0, 7]);

      await tester.pumpWidget(
        wrap(FeedingCountChart(points: points, height: 144)),
      );
      await tester.pumpAndSettle();

      final chart = tester.widget<BarChart>(find.byType(BarChart));
      expect(chart.data.maxY, greaterThan(10));

      final expected = ['8', '', '6', '10', '3', '', '7'];
      for (var i = 0; i < points.length; i++) {
        final label = chart.data.barGroups[i].barRods.single.label;
        if (expected[i].isEmpty) {
          expect(label.show, isFalse);
        } else {
          expect(label.show, isTrue);
          expect(label.text, expected[i]);
        }
      }

      expect(find.text('S'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('sleep chart keeps labels after a selected-day rebuild', (
    tester,
  ) async {
    final points = weekPoints([2, 1, 0, 4, 2, 1, 3]);

    await tester.pumpWidget(wrap(SleepHoursChart(points: points)));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      wrap(SleepHoursChart(points: points, selectedDay: points[3].day)),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(
      chart.data.barGroups
          .where((g) => g.barRods.single.label.show)
          .map((g) => g.barRods.single.label.text),
      ['2h', '1h', '4h', '2h', '1h', '3h'],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a sleep bar still reports the day', (tester) async {
    DateTime? tapped;
    final points = weekPoints([2, 1, 3, 4, 2, 1, 3]);

    await tester.pumpWidget(
      wrap(
        SleepHoursChart(points: points, onDaySelected: (day) => tapped = day),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BarChart));
    await tester.pump();

    expect(tapped, isNotNull);
  });

  testWidgets(
    'stats screen titles identify sleep vs feedings on a 360px phone',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      final days = [for (var i = 0; i < 7; i++) monday.add(Duration(days: i))];
      final stats = PeriodStats(
        period: StatsPeriod.week,
        rangeStart: days.first,
        rangeEnd: days.last,
        feedingCount: 24,
        sleepTotal: const Duration(hours: 14),
        diaperCount: 0,
        waterMl: 0,
        avgSleepDuration: Duration.zero,
        avgFeedingInterval: Duration.zero,
        medianFeedingInterval: Duration.zero,
        babyTrend: WeightTrend.unknown,
        sleepHoursByDay: [
          for (var i = 0; i < days.length; i++)
            DailyMetric(day: days[i], value: i == 3 ? 0 : 2 + i * 0.25),
        ],
        feedingCountByDay: [
          for (var i = 0; i < days.length; i++)
            DailyMetric(day: days[i], value: i == 1 ? 0 : (6 + i).toDouble()),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [periodStatsProvider.overrideWithValue(stats)],
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('pt', 'PT'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const StatsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sono'), findsAtLeastNWidgets(2));
      expect(find.text('Alimentações'), findsAtLeastNWidgets(2));
      expect(find.text('horas por dia'), findsOneWidget);
      expect(find.text('por dia'), findsOneWidget);
      expect(find.text('Toca numa barra'), findsOneWidget);

      final sleepSubtitle = tester.getTopLeft(find.text('horas por dia'));
      final sleepChart = tester.getTopLeft(find.byType(SleepHoursChart));
      final feedingSubtitle = tester.getTopLeft(find.text('por dia'));
      final feedingChart = tester.getTopLeft(find.byType(FeedingCountChart));
      expect(sleepSubtitle.dy, lessThan(sleepChart.dy));
      expect(sleepChart.dy, lessThan(feedingSubtitle.dy));
      expect(feedingSubtitle.dy, lessThan(feedingChart.dy));

      final sleepBars = tester.widget<BarChart>(
        find.descendant(
          of: find.byType(SleepHoursChart),
          matching: find.byType(BarChart),
        ),
      );
      expect(
        sleepBars.data.barGroups.any((g) => g.barRods.single.label.show),
        isTrue,
      );

      final feedingBars = tester.widget<BarChart>(
        find.descendant(
          of: find.byType(FeedingCountChart),
          matching: find.byType(BarChart),
        ),
      );
      expect(
        feedingBars.data.barGroups.any((g) => g.barRods.single.label.show),
        isTrue,
      );

      expect(tester.takeException(), isNull);
    },
  );
}
