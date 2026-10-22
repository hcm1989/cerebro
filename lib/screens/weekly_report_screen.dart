import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_localizations.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/duration_format.dart';
import '../utils/weekday_letter.dart';
import '../utils/weekly_report.dart';
import '../utils/weekly_report_text.dart';
import '../widgets/charts/bar_value_label.dart';
import '../widgets/compact_ui.dart';

class WeeklyReportScreen extends ConsumerStatefulWidget {
  const WeeklyReportScreen({super.key, this.initialMonday});

  final DateTime? initialMonday;

  @override
  ConsumerState<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  late DateTime _monday;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialMonday;
    _monday = startOfLocalWeek(initial ?? DateTime.now());
  }

  DateTime get _currentMonday => startOfLocalWeek(DateTime.now());

  bool get _canGoNext =>
      !addLocalDays(_monday, 7).isAfter(_currentMonday);

  void _previous() {
    setState(() => _monday = addLocalDays(_monday, -7));
  }

  void _next() {
    if (!_canGoNext) return;
    setState(() => _monday = addLocalDays(_monday, 7));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dark = isDarkSurface(context);
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final report = buildWeeklyReport(
      weekStart: _monday,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      weights: ref.watch(weightListProvider),
      inventory: ref.watch(inventoryListProvider),
    );
    final rangeLabel = formatWeekRangeLabel(report.weekStart, locale);
    final title = l10n.weeklyReportTitle(rangeLabel);
    final summary = report.isEmpty ? '' : weeklySummaryLine(l10n, report);

    return CompactPageScaffold(
      title: l10n.weeklyReport,
      actions: [
        IconButton(
          tooltip: l10n.shareReport,
          onPressed: () {
            final text = weeklyReportShareText(
              l10n: l10n,
              report: report,
              rangeLabel: rangeLabel,
            );
            SharePlus.instance.share(ShareParams(text: text, subject: title));
          },
          icon: const Icon(Icons.ios_share),
        ),
      ],
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.selectDay,
              onPressed: _previous,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                rangeLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.selectDay,
              onPressed: _canGoNext ? _next : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (report.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 16),
            child: Text(
              l10n.weeklyReportEmpty,
              style: TextStyle(
                fontSize: 15,
                letterSpacing: 0.15,
                color: muted,
              ),
            ),
          )
        else ...[
          if (summary.isNotEmpty) ...[
            Text(
              summary,
              style: TextStyle(
                fontSize: 16,
                letterSpacing: 0.15,
                fontWeight: FontWeight.w600,
                color: dark ? AppColors.onSurface : AppColors.lightText,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (report.sleepTotal > Duration.zero)
            _SectionCard(
              title: l10n.sleep,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatHoursMinutes(report.sleepTotal),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.15,
                      color: dark ? AppColors.onSurface : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SleepDayRow(
                    monday: report.weekStart,
                    sleepByDay: report.sleepByDay,
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                ],
              ),
            ),
          if (report.feedingCount > 0)
            _SectionCard(
              title: l10n.feeding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reportFeedCount(report.feedingCount),
                    style: _lineStyle(dark),
                  ),
                  Text(
                    l10n.weeklyAvgPerDay(
                      formatAvgPerDay(report.avgFeedsPerDay),
                    ),
                    style: _lineStyle(dark),
                  ),
                  if (report.avgFeedingInterval != null)
                    Text(
                      l10n.reportAvgGap(
                        formatHoursMinutes(report.avgFeedingInterval!),
                      ),
                      style: _lineStyle(dark),
                    ),
                ],
              ),
            ),
          if (report.diaperCount > 0)
            _SectionCard(
              title: l10n.diapers,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      '${report.diaperCount}',
                      if (report.wetCount > 0)
                        l10n.reportWetCount(report.wetCount),
                      if (report.dirtyCount > 0)
                        l10n.reportDirtyCount(report.dirtyCount),
                      if (report.bothCount > 0)
                        l10n.reportBothCount(report.bothCount),
                    ].join(' · '),
                    style: _lineStyle(dark),
                  ),
                  if (report.wipesUsed > 0)
                    Text(
                      l10n.reportWipesUsed(report.wipesUsed),
                      style: _lineStyle(dark),
                    ),
                ],
              ),
            ),
          _SectionCard(
            title: l10n.weight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (report.lastWeightKg == null)
                  Text(l10n.weeklyNoWeigh, style: _lineStyle(dark))
                else ...[
                  Text(
                    l10n.kilograms(formatKg(report.lastWeightKg!)),
                    style: _lineStyle(dark),
                  ),
                  if (report.weightDeltaKg != null)
                    Text(
                      l10n.weeklyWeightDelta(
                        formatWeightDelta(report.weightDeltaKg!),
                      ),
                      style: _lineStyle(dark),
                    ),
                ],
              ],
            ),
          ),
        ],
        if (report.diapersRemaining != null ||
            report.wipesRemaining != null) ...[
          _SectionCard(
            title: l10n.stock,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (report.diapersRemaining != null)
                  Text(
                    '${l10n.diapersStock} ${report.diapersRemaining}',
                    style: _lineStyle(dark),
                  ),
                if (report.wipesRemaining != null)
                  Text(
                    '${l10n.wipesStock} ${report.wipesRemaining}',
                    style: _lineStyle(dark),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          l10n.notMedicalAdvice,
          style: TextStyle(fontSize: 12, letterSpacing: 0.15, color: muted),
        ),
      ],
    );
  }

  TextStyle _lineStyle(bool dark) {
    return TextStyle(
      fontSize: 15,
      letterSpacing: 0.15,
      color: dark ? AppColors.onSurface : AppColors.lightText,
    );
  }
}

class _SleepDayRow extends StatelessWidget {
  const _SleepDayRow({
    required this.monday,
    required this.sleepByDay,
    required this.languageCode,
  });

  final DateTime monday;
  final List<Duration> sleepByDay;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Column(
              children: [
                Text(
                  weekdayLetter(
                    addLocalDays(monday, i),
                    languageCode: languageCode,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.2,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatChartSleepHours(
                    sleepByDay[i].inMicroseconds /
                        Duration.microsecondsPerHour,
                  ).ifEmpty('—'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                    color: dark ? AppColors.onSurface : AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
              child,
            ],
          ),
        ),
      ),
    );
  }
}
