import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_cue_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/symptom_provider.dart';
import '../providers/water_provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_colors.dart';
import '../utils/daily_report.dart';
import '../utils/daily_report_text.dart';
import '../utils/date_utils.dart';
import '../utils/duration_format.dart';
import 'compact_ui.dart';

Future<void> showDailyReportSheet({
  required BuildContext context,
  required DateTime day,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? AppColors.surface
        : Theme.of(context).colorScheme.surface,
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * 0.72;
      return SizedBox(
        height: height,
        child: DailyReportSheet(day: day),
      );
    },
  );
}

class DailyReportSheet extends ConsumerWidget {
  const DailyReportSheet({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final localDay = startOfLocalDay(day);
    final yesterday = localDay.subtract(const Duration(days: 1));
    final now = DateTime.now();
    final previous = buildDailyReport(
      day: yesterday,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      waters: ref.watch(waterListProvider),
      weights: ref.watch(weightListProvider),
      symptoms: ref.watch(symptomListProvider),
      medications: ref.watch(medicationListProvider),
      cues: ref.watch(sleepCueListProvider),
      notes: ref.watch(noteListProvider),
      now: now,
    );
    final report = buildDailyReport(
      day: localDay,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      waters: ref.watch(waterListProvider),
      weights: ref.watch(weightListProvider),
      symptoms: ref.watch(symptomListProvider),
      medications: ref.watch(medicationListProvider),
      cues: ref.watch(sleepCueListProvider),
      notes: ref.watch(noteListProvider),
      previous: previous,
      now: now,
    );
    final dateLabel = formatReportDayLabel(localDay, locale);
    final title = l10n.reportTitle(dateLabel);
    final dark = isDarkSurface(context);
    final vs = report.isEmpty ? '' : reportVsYesterdayLine(l10n, report);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: dark
                        ? AppColors.onSurface
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.shareReport,
                onPressed: () {
                  final text = dailyReportShareText(
                    l10n: l10n,
                    report: report,
                    dateLabel: dateLabel,
                  );
                  SharePlus.instance.share(
                    ShareParams(text: text, subject: title),
                  );
                },
                icon: const Icon(Icons.ios_share),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              if (report.isEmpty)
                Text(
                  l10n.reportEmptyDay,
                  style: TextStyle(
                    fontSize: 15,
                    letterSpacing: 0.15,
                    color: dark
                        ? AppColors.muted
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else ...[
                if (report.feedingCount > 0)
                  _ReportCard(
                    title: l10n.feeding,
                    lines: [
                      l10n.reportFeedCount(report.feedingCount),
                      if (report.lastFeedingAt != null)
                        l10n.reportLastFeed(
                          formatReportClock(report.lastFeedingAt!),
                        ),
                      if (report.avgFeedingGap != null)
                        l10n.reportAvgGap(
                          formatHoursMinutes(report.avgFeedingGap!),
                        ),
                    ],
                  ),
                if (report.sleepTotal > Duration.zero ||
                    report.bedtime != null ||
                    report.wakeAt != null)
                  _ReportCard(
                    title: l10n.sleep,
                    lines: [
                      if (report.sleepTotal > Duration.zero)
                        formatHoursMinutes(report.sleepTotal),
                      [
                        if (report.bedtime != null)
                          l10n.reportBedtime(
                            formatReportClock(report.bedtime!),
                          ),
                        if (report.wakeAt != null)
                          l10n.reportWake(formatReportClock(report.wakeAt!)),
                      ].join(' · '),
                    ],
                  ),
                if (report.diaperCount > 0)
                  _ReportCard(
                    title: l10n.diapers,
                    lines: [
                      [
                        '${report.diaperCount}',
                        if (report.wetCount > 0)
                          l10n.reportWetCount(report.wetCount),
                        if (report.dirtyCount > 0)
                          l10n.reportDirtyCount(report.dirtyCount),
                        if (report.bothCount > 0)
                          l10n.reportBothCount(report.bothCount),
                      ].join(' · '),
                      if (report.wipesUsed > 0)
                        l10n.reportWipesUsed(report.wipesUsed),
                    ],
                  ),
                if (report.waterMl != null)
                  _ReportCard(
                    title: l10n.water,
                    lines: [l10n.milliliters(report.waterMl!)],
                  ),
                if (report.babyKg != null)
                  _ReportCard(
                    title: l10n.weight,
                    lines: [l10n.kilograms(report.babyKg!.toString())],
                  ),
                if (report.healthCount > 0)
                  _ReportCard(
                    title: l10n.health,
                    lines: [l10n.reportHealthCount(report.healthCount)],
                  ),
                if (report.cueCount > 0)
                  _ReportCard(
                    title: l10n.sleepCuesShort,
                    lines: [l10n.reportCuesCount(report.cueCount)],
                  ),
                if (report.noteCount > 0)
                  _ReportCard(
                    title: l10n.notes,
                    lines: [l10n.reportNotesCount(report.noteCount)],
                  ),
                if (vs.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    vs,
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 0.15,
                      color: dark
                          ? AppColors.muted
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class TodaySummaryCard extends StatelessWidget {
  const TodaySummaryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: compactTileDecoration(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.summarize_outlined,
                      size: 20,
                      color: compactAccent(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.todaySummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.15,
                          color: dark
                              ? AppColors.onSurface
                              : AppColors.lightText,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: dark
                          ? AppColors.muted
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final visible = [
      for (final line in lines)
        if (line.trim().isNotEmpty) line,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: compactTileDecoration(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 0.2,
                  fontWeight: FontWeight.w600,
                  color: compactAccent(context),
                ),
              ),
              const SizedBox(height: 4),
              for (final line in visible)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    line,
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 0.15,
                      color: dark
                          ? AppColors.onSurface
                          : AppColors.lightText,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
