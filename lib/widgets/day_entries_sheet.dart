import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/water_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/day_entries.dart';
import '../utils/duration_format.dart';
import 'compact_ui.dart';

Future<void> showDayEntriesSheet({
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
      final height = MediaQuery.sizeOf(context).height * 0.58;
      return SizedBox(
        height: height,
        child: DayEntriesSheet(day: day),
      );
    },
  );
}

String formatChartDayTitle(BuildContext context, DateTime day) {
  final l10n = AppLocalizations.of(context);
  if (isSameLocalDay(day, DateTime.now())) return l10n.today;
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).format(day.toLocal());
}

class DayEntriesSheet extends ConsumerWidget {
  const DayEntriesSheet({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final snapshot = snapshotForLocalDay(
      day: day,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      waters: ref.watch(waterListProvider),
    );
    final rows = <_Row>[
      for (final feeding in snapshot.feedings)
        _Row(
          icon: Icons.restaurant_outlined,
          at: feeding.at,
          path: '/feeding?id=${feeding.id}',
        ),
      for (final session in snapshot.sleeps)
        _Row(
          icon: Icons.bedtime_outlined,
          at: session.start,
          path: '/sleep?id=${session.id}',
        ),
      for (final diaper in snapshot.diapers)
        _Row(
          icon: Icons.baby_changing_station,
          at: diaper.at,
          path: '/diaper?id=${diaper.id}',
        ),
      for (final entry in snapshot.waters)
        _Row(
          icon: Icons.water_drop_outlined,
          at: entry.at,
          path: '/water?id=${entry.id}',
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            formatChartDayTitle(context, day),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricChip(
                  value: '${snapshot.feedingCount}',
                  label: l10n.feedings,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricChip(
                  value: formatHoursMinutes(snapshot.sleepTotal),
                  label: l10n.sleep,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricChip(
                  value: '${snapshot.diaperCount}',
                  label: l10n.diapers,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricChip(
                  value: '${snapshot.waterMl}',
                  label: l10n.water,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AvgLine(
            label: l10n.averageSleepDuration,
            value: _durationOrDash(l10n, snapshot.avgSleepDuration),
          ),
          _AvgLine(
            label: l10n.averageFeedingInterval,
            value: _durationOrDash(l10n, snapshot.avgFeedingInterval),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: snapshot.isEmpty
                ? Center(
                    child: Text(
                      l10n.noData,
                      style: TextStyle(
                        color: isDarkSurface(context)
                            ? AppColors.muted
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 44,
                        leading: Icon(row.icon, color: compactAccent(context)),
                        title: Text(
                          DateFormat.Hm(locale).format(row.at.toLocal()),
                          style: const TextStyle(
                            fontSize: 15,
                            letterSpacing: 0.15,
                          ),
                        ),
                        onTap: () => context.push(row.path),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Row {
  const _Row({required this.icon, required this.at, required this.path});

  final IconData icon;
  final DateTime at;
  final String path;
}

class _AvgLine extends StatelessWidget {
  const _AvgLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkSurface(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: dark
                    ? AppColors.muted
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

String _durationOrDash(AppLocalizations l10n, Duration? value) {
  if (value == null) return l10n.emDash;
  return formatHoursMinutes(value);
}
