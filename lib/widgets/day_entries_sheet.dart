import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/mother_sleep.dart';
import '../models/sleep_session.dart';
import '../models/water_entry.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/water_provider.dart';
import '../utils/date_utils.dart';
import '../utils/day_entries.dart';
import '../utils/duration_format.dart';
import 'empty_state.dart';

Future<void> showDayEntriesSheet({
  required BuildContext context,
  required DateTime day,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * 0.82;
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
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 48.0;
    final theme = Theme.of(context);
    final snapshot = snapshotForLocalDay(
      day: day,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      waters: ref.watch(waterListProvider),
    );
    final motherSleeps = motherSleepsOnLocalDay(
      ref.watch(motherSleepListProvider),
      day,
    );
    final motherSleepTotal = motherSleepTotalOnLocalDay(motherSleeps, day);
    final motherAvg = averageMotherSleepDuration(motherSleeps);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            formatChartDayTitle(context, day),
            style: theme.textTheme.titleLarge,
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(l10n.dayTotals, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _Metric(label: l10n.feedings, value: '${snapshot.feedingCount}'),
              _Metric(
                label: l10n.sleep,
                value: formatHoursMinutes(snapshot.sleepTotal),
              ),
              _Metric(
                label: l10n.motherSleep,
                value: formatHoursMinutes(motherSleepTotal),
              ),
              _Metric(label: l10n.diapers, value: '${snapshot.diaperCount}'),
              _Metric(
                label: l10n.water,
                value: l10n.milliliters(snapshot.waterMl),
              ),
              const SizedBox(height: 20),
              Text(l10n.dayAverages, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _Metric(
                label: l10n.averageSleepDuration,
                value: _durationOrDash(l10n, snapshot.avgSleepDuration),
              ),
              _Metric(
                label: l10n.averageMotherSleepDuration,
                value: _durationOrDash(l10n, motherAvg),
              ),
              _Metric(
                label: l10n.averageFeedingInterval,
                value: _durationOrDash(l10n, snapshot.avgFeedingInterval),
              ),
              _Metric(
                label: l10n.averageFeedingDuration,
                value: _durationOrDash(l10n, snapshot.avgFeedingDuration),
              ),
              _Metric(
                label: l10n.averageFeedingQuantity,
                value: snapshot.avgFeedingQuantityMl == null
                    ? l10n.emDash
                    : l10n.milliliters(snapshot.avgFeedingQuantityMl!),
              ),
              if (snapshot.isEmpty && motherSleeps.isEmpty) ...[
                const SizedBox(height: 24),
                SizedBox(
                  height: 180,
                  child: EmptyState(
                    icon: Icons.inbox_outlined,
                    message: l10n.emptyRecordsThisDay,
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                if (motherSleeps.isNotEmpty)
                  _Section(
                    title: l10n.motherSleep,
                    initiallyExpanded: false,
                    children: [
                      for (final session in motherSleeps)
                        _MotherSleepTile(
                          session: session,
                          minTileHeight: minTileHeight,
                          onOpen: () =>
                              context.push('/mother-sleep?id=${session.id}'),
                        ),
                    ],
                  ),
                if (snapshot.sleeps.isNotEmpty)
                  _Section(
                    title: l10n.sleep,
                    initiallyExpanded: false,
                    children: [
                      for (final session in snapshot.sleeps)
                        _SleepTile(
                          session: session,
                          minTileHeight: minTileHeight,
                          onOpen: () =>
                              context.push('/sleep?id=${session.id}'),
                        ),
                    ],
                  ),
                if (snapshot.feedings.isNotEmpty)
                  _Section(
                    title: l10n.feedings,
                    initiallyExpanded: false,
                    children: [
                      for (final feeding in snapshot.feedings)
                        _FeedingTile(
                          feeding: feeding,
                          minTileHeight: minTileHeight,
                          onOpen: () =>
                              context.push('/feeding?id=${feeding.id}'),
                        ),
                    ],
                  ),
                if (snapshot.diapers.isNotEmpty)
                  _Section(
                    title: l10n.diapers,
                    initiallyExpanded: false,
                    children: [
                      for (final diaper in snapshot.diapers)
                        _DiaperTile(
                          diaper: diaper,
                          minTileHeight: minTileHeight,
                          onOpen: () =>
                              context.push('/diaper?id=${diaper.id}'),
                        ),
                    ],
                  ),
                if (snapshot.waters.isNotEmpty)
                  _Section(
                    title: l10n.water,
                    initiallyExpanded: false,
                    children: [
                      for (final entry in snapshot.waters)
                        _WaterTile(
                          entry: entry,
                          minTileHeight: minTileHeight,
                          onOpen: () =>
                              context.push('/water?id=${entry.id}'),
                        ),
                    ],
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _durationOrDash(AppLocalizations l10n, Duration? value) {
  if (value == null) return l10n.emDash;
  return formatHoursMinutes(value);
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    required this.initiallyExpanded,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: EdgeInsets.zero,
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        children: children,
      ),
    );
  }
}

class _MotherSleepTile extends StatelessWidget {
  const _MotherSleepTile({
    required this.session,
    required this.minTileHeight,
    required this.onOpen,
  });

  final MotherSleep session;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final hm = DateFormat.Hm(locale);
    final start = hm.format(session.startAt.toLocal());
    final end = session.endAt == null
        ? '…'
        : hm.format(session.effectiveEnd.toLocal());
    final duration = formatHoursMinutes(session.duration);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: const Icon(Icons.nightlight, color: Color(0xFF9575CD)),
      title: Text(l10n.sleepTimeRange(start, end)),
      subtitle: Text(
        session.isInProgress ? l10n.inProgressDuration(duration) : duration,
      ),
      trailing: IconButton(
        tooltip: l10n.edit,
        style: IconButton.styleFrom(
          minimumSize: Size(minTileHeight, minTileHeight),
        ),
        icon: const Icon(Icons.edit),
        onPressed: onOpen,
      ),
    );
  }
}

class _SleepTile extends StatelessWidget {
  const _SleepTile({
    required this.session,
    required this.minTileHeight,
    required this.onOpen,
  });

  final SleepSession session;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final hm = DateFormat.Hm(locale);
    final start = hm.format(session.start.toLocal());
    final end = session.end == null ? '…' : hm.format(session.end!.toLocal());
    final duration = formatHoursMinutes(session.duration);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: const Icon(Icons.bedtime),
      title: Text(l10n.sleepTimeRange(start, end)),
      subtitle: Text(
        session.isInProgress ? l10n.inProgressDuration(duration) : duration,
      ),
      trailing: IconButton(
        tooltip: l10n.edit,
        style: IconButton.styleFrom(
          minimumSize: Size(minTileHeight, minTileHeight),
        ),
        icon: const Icon(Icons.edit),
        onPressed: onOpen,
      ),
    );
  }
}

class _FeedingTile extends StatelessWidget {
  const _FeedingTile({
    required this.feeding,
    required this.minTileHeight,
    required this.onOpen,
  });

  final Feeding feeding;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale).format(feeding.at.toLocal());
    final kind = feeding.kind == FeedingKind.bottle ? l10n.bottle : l10n.breast;
    final parts = <String>[
      formatHoursMinutes(Duration(seconds: feeding.durationSeconds)),
    ];
    if (feeding.quantityMl != null) {
      parts.add(l10n.milliliters(feeding.quantityMl!));
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: const Icon(Icons.restaurant),
      title: Text('$time · $kind'),
      subtitle: Text(parts.join(' · ')),
      trailing: IconButton(
        tooltip: l10n.edit,
        style: IconButton.styleFrom(
          minimumSize: Size(minTileHeight, minTileHeight),
        ),
        icon: const Icon(Icons.edit),
        onPressed: onOpen,
      ),
    );
  }
}

class _DiaperTile extends StatelessWidget {
  const _DiaperTile({
    required this.diaper,
    required this.minTileHeight,
    required this.onOpen,
  });

  final Diaper diaper;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final kind = switch (diaper.kind) {
      DiaperKind.wet => l10n.wet,
      DiaperKind.dirty => l10n.dirty,
      DiaperKind.both => l10n.wetAndDirty,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: const Icon(Icons.baby_changing_station),
      title: Text(kind),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(DateFormat.Hm(locale).format(diaper.at.toLocal())),
          IconButton(
            tooltip: l10n.edit,
            style: IconButton.styleFrom(
              minimumSize: Size(minTileHeight, minTileHeight),
            ),
            icon: const Icon(Icons.edit),
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

class _WaterTile extends StatelessWidget {
  const _WaterTile({
    required this.entry,
    required this.minTileHeight,
    required this.onOpen,
  });

  final WaterEntry entry;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: const Icon(Icons.water_drop),
      title: Text(l10n.milliliters(entry.ml)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(DateFormat.Hm(locale).format(entry.at.toLocal())),
          IconButton(
            tooltip: l10n.edit,
            style: IconButton.styleFrom(
              minimumSize: Size(minTileHeight, minTileHeight),
            ),
            icon: const Icon(Icons.edit),
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}
