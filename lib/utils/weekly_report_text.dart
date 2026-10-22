import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'duration_format.dart';
import 'weekly_report.dart';

String formatWeekRangeLabel(DateTime monday, String locale) {
  final start = monday.toLocal();
  final end = DateTime(start.year, start.month, start.day + 6);
  final endLabel = DateFormat('d MMM', locale).format(end).replaceAll(' de ', ' ');
  if (start.month == end.month && start.year == end.year) {
    return '${DateFormat('d', locale).format(start)}–$endLabel';
  }
  final startLabel =
      DateFormat('d MMM', locale).format(start).replaceAll(' de ', ' ');
  return '$startLabel–$endLabel';
}

String weeklyWeekdayWhen(AppLocalizations l10n, int weekday) {
  return switch (weekday) {
    DateTime.monday => l10n.weeklyWhenMon,
    DateTime.tuesday => l10n.weeklyWhenTue,
    DateTime.wednesday => l10n.weeklyWhenWed,
    DateTime.thursday => l10n.weeklyWhenThu,
    DateTime.friday => l10n.weeklyWhenFri,
    DateTime.saturday => l10n.weeklyWhenSat,
    DateTime.sunday => l10n.weeklyWhenSun,
    _ => l10n.weeklyWhenMon,
  };
}

String weeklySummaryLine(AppLocalizations l10n, WeeklyReport report) {
  if (report.isEmpty) return '';
  final parts = <String>[];
  final shortDay = report.shortSleepWeekday;
  if (shortDay != null) {
    parts.add(l10n.weeklyShortSleep(weeklyWeekdayWhen(l10n, shortDay)));
  }
  final mostDay = report.mostFeedsWeekday;
  if (mostDay != null && report.mostFeedsCount > 0) {
    parts.add(
      l10n.weeklyMostFeeds(
        report.mostFeedsCount,
        weeklyWeekdayWhen(l10n, mostDay),
      ),
    );
  }
  if (parts.isNotEmpty) return parts.join(' ');
  return l10n.weeklySummaryFallback(
    report.feedingCount,
    formatHoursMinutes(report.sleepTotal),
  );
}

String formatKg(double kg) {
  final text = kg.toStringAsFixed(2);
  if (text.endsWith('0')) {
    final one = kg.toStringAsFixed(1);
    if (one.endsWith('0')) return kg.round().toString();
    return one;
  }
  return text;
}

String formatWeightDelta(double delta) {
  final abs = formatKg(delta.abs());
  return delta.isNegative ? '−$abs kg' : '+$abs kg';
}

String formatAvgPerDay(double value) {
  if ((value - value.round()).abs() < 0.05) return '${value.round()}';
  return value.toStringAsFixed(1);
}

String weeklyReportShareText({
  required AppLocalizations l10n,
  required WeeklyReport report,
  required String rangeLabel,
}) {
  final title = l10n.weeklyReportTitle(rangeLabel);
  if (report.isEmpty) {
    return '$title\n\n${l10n.weeklyReportEmpty}';
  }

  final blocks = <String>[title];
  final summary = weeklySummaryLine(l10n, report);
  if (summary.isNotEmpty) blocks.add(summary);

  if (report.sleepTotal > Duration.zero) {
    blocks.add('${l10n.sleep}\n${formatHoursMinutes(report.sleepTotal)}');
  }

  if (report.feedingCount > 0) {
    final lines = <String>[
      l10n.feeding,
      l10n.reportFeedCount(report.feedingCount),
      l10n.weeklyAvgPerDay(formatAvgPerDay(report.avgFeedsPerDay)),
      if (report.avgFeedingInterval != null)
        l10n.reportAvgGap(formatHoursMinutes(report.avgFeedingInterval!)),
    ];
    blocks.add(lines.join('\n'));
  }

  if (report.diaperCount > 0) {
    final parts = <String>[
      '${report.diaperCount}',
      if (report.wetCount > 0) l10n.reportWetCount(report.wetCount),
      if (report.dirtyCount > 0) l10n.reportDirtyCount(report.dirtyCount),
      if (report.bothCount > 0) l10n.reportBothCount(report.bothCount),
    ];
    final lines = <String>[l10n.diapers, parts.join(' · ')];
    if (report.wipesUsed > 0) {
      lines.add(l10n.reportWipesUsed(report.wipesUsed));
    }
    blocks.add(lines.join('\n'));
  }

  if (report.lastWeightKg != null) {
    final lines = <String>[
      l10n.weight,
      l10n.kilograms(formatKg(report.lastWeightKg!)),
      if (report.weightDeltaKg != null)
        l10n.weeklyWeightDelta(formatWeightDelta(report.weightDeltaKg!)),
    ];
    blocks.add(lines.join('\n'));
  } else {
    blocks.add('${l10n.weight}\n${l10n.weeklyNoWeigh}');
  }

  if (report.diapersRemaining != null || report.wipesRemaining != null) {
    final lines = <String>[l10n.stock];
    if (report.diapersRemaining != null) {
      lines.add('${l10n.diapersStock} ${report.diapersRemaining}');
    }
    if (report.wipesRemaining != null) {
      lines.add('${l10n.wipesStock} ${report.wipesRemaining}');
    }
    blocks.add(lines.join('\n'));
  }

  return blocks.join('\n\n');
}
