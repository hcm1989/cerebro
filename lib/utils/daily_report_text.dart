import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'daily_report.dart';
import 'duration_format.dart';

String formatReportDayLabel(DateTime day, String locale) {
  return DateFormat('d MMM', locale).format(day.toLocal()).replaceAll(' de ', ' ');
}

String formatReportClock(DateTime value) {
  final local = value.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatReportSleepDelta(Duration delta) {
  final label = formatHoursMinutes(delta.abs());
  return delta.isNegative ? '−$label' : '+$label';
}

String reportVsYesterdayLine(AppLocalizations l10n, DailyReport report) {
  final vs = report.vsYesterday;
  if (vs == null) return '';
  return switch (vs) {
    DailyReportVsYesterday.lessSleep => l10n.reportLessSleep(
      formatReportSleepDelta(report.sleepDelta ?? Duration.zero),
    ),
    DailyReportVsYesterday.moreSleep => l10n.reportMoreSleep(
      formatReportSleepDelta(report.sleepDelta ?? Duration.zero),
    ),
    DailyReportVsYesterday.moreFeeds => l10n.reportMoreFeeds,
    DailyReportVsYesterday.fewerFeeds => l10n.reportFewerFeeds,
    DailyReportVsYesterday.similar => l10n.reportSimilarDay,
  };
}

String dailyReportShareText({
  required AppLocalizations l10n,
  required DailyReport report,
  required String dateLabel,
}) {
  final title = l10n.reportTitle(dateLabel);
  if (report.isEmpty) {
    return '$title\n\n${l10n.reportEmptyDay}';
  }

  final blocks = <String>[title];

  if (report.feedingCount > 0) {
    final lines = <String>[
      l10n.feeding,
      l10n.reportFeedCount(report.feedingCount),
      if (report.lastFeedingAt != null)
        l10n.reportLastFeed(formatReportClock(report.lastFeedingAt!)),
      if (report.avgFeedingGap != null)
        l10n.reportAvgGap(formatHoursMinutes(report.avgFeedingGap!)),
    ];
    blocks.add(lines.join('\n'));
  }

  if (report.sleepTotal > Duration.zero ||
      report.bedtime != null ||
      report.wakeAt != null) {
    final lines = <String>[l10n.sleep];
    if (report.sleepTotal > Duration.zero) {
      lines.add(formatHoursMinutes(report.sleepTotal));
    }
    final night = [
      if (report.bedtime != null)
        l10n.reportBedtime(formatReportClock(report.bedtime!)),
      if (report.wakeAt != null)
        l10n.reportWake(formatReportClock(report.wakeAt!)),
    ];
    if (night.isNotEmpty) lines.add(night.join(' · '));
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

  if (report.waterMl != null) {
    blocks.add('${l10n.water}\n${l10n.milliliters(report.waterMl!)}');
  }
  if (report.babyKg != null) {
    blocks.add('${l10n.weight}\n${l10n.kilograms(report.babyKg!.toString())}');
  }
  if (report.healthCount > 0) {
    blocks.add(l10n.reportHealthCount(report.healthCount));
  }
  if (report.cueCount > 0) {
    blocks.add(l10n.reportCuesCount(report.cueCount));
  }
  if (report.noteCount > 0) {
    blocks.add(l10n.reportNotesCount(report.noteCount));
  }

  final vs = reportVsYesterdayLine(l10n, report);
  if (vs.isNotEmpty) blocks.add(vs);

  return blocks.join('\n\n');
}
