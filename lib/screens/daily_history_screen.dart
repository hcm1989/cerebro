import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/timeline_entry.dart';
import '../models/weight_entry.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/water_provider.dart';
import '../providers/weight_provider.dart';
import '../utils/date_utils.dart';
import '../utils/duration_format.dart';
import '../widgets/empty_state.dart';

class DailyHistoryScreen extends ConsumerWidget {
  const DailyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final entries = timelineForLocalDay(
      today,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      weights: ref.watch(weightListProvider),
      waters: ref.watch(waterListProvider),
    );
    final notes = [
      for (final note in ref.watch(noteListProvider))
        if (isSameLocalDay(note.date, today)) note,
    ];
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 48.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.history),
        actions: [
          IconButton(
            tooltip: l10n.addNote,
            icon: const Icon(Icons.note_add),
            onPressed: () => context.push('/notes/new'),
          ),
        ],
      ),
      body: entries.isEmpty && notes.isEmpty
          ? EmptyState(
              icon: Icons.inbox_outlined,
              message: l10n.emptyHistoryHint,
            )
          : ListView(
              children: [
                for (final entry in entries) ...[
                  _TimelineTile(
                    entry: entry,
                    minTileHeight: minTileHeight,
                  ),
                  const Divider(height: 1),
                ],
                if (notes.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      l10n.notes,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final note in notes)
                    _HistoryNoteTile(
                      note: note,
                      minTileHeight: minTileHeight,
                    ),
                ],
              ],
            ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.entry, required this.minTileHeight});

  final TimelineEntry entry;
  final double minTileHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final visual = _visualFor(l10n, entry);
    return ListTile(
      minTileHeight: minTileHeight,
      leading: Icon(visual.icon),
      title: Text(visual.label),
      subtitle: Text(visual.value),
      trailing: Text(DateFormat.Hm(locale).format(entry.at)),
    );
  }
}

class _HistoryNoteTile extends StatelessWidget {
  const _HistoryNoteTile({required this.note, required this.minTileHeight});

  final Note note;
  final double minTileHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final linkLabel = switch (note.linkedKind) {
      NoteLinkKind.none => null,
      NoteLinkKind.feeding => l10n.feeding,
      NoteLinkKind.sleep => l10n.sleep,
    };
    return ListTile(
      minTileHeight: minTileHeight,
      leading: const Icon(Icons.note),
      title: Text(
        note.text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: linkLabel == null ? null : Text(linkLabel),
      trailing: Text(DateFormat.Hm(locale).format(note.at)),
    );
  }
}

class _TileVisual {
  const _TileVisual({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

_TileVisual _visualFor(AppLocalizations l10n, TimelineEntry entry) {
  return switch (entry) {
    FeedingTimelineEntry(:final feeding) => _TileVisual(
      icon: Icons.restaurant,
      label: l10n.feeding,
      value: _feedingValue(l10n, feeding),
    ),
    SleepTimelineEntry(:final session) => _TileVisual(
      icon: Icons.bedtime,
      label: l10n.sleep,
      value: _sleepValue(l10n, session),
    ),
    DiaperTimelineEntry(:final diaper) => _TileVisual(
      icon: Icons.baby_changing_station,
      label: l10n.diaper,
      value: _diaperValue(l10n, diaper),
    ),
    WeightTimelineEntry(:final entry) => _TileVisual(
      icon: Icons.monitor_weight,
      label: l10n.weight,
      value: _weightValue(l10n, entry),
    ),
    WaterTimelineEntry(:final entry) => _TileVisual(
      icon: Icons.water_drop,
      label: l10n.water,
      value: l10n.milliliters(entry.ml),
    ),
  };
}

String _feedingValue(AppLocalizations l10n, Feeding feeding) {
  if (feeding.kind == FeedingKind.bottle && feeding.quantityMl != null) {
    return l10n.milliliters(feeding.quantityMl!);
  }
  return formatHoursMinutes(Duration(seconds: feeding.durationSeconds));
}

String _sleepValue(AppLocalizations l10n, SleepSession session) {
  final duration = formatHoursMinutes(session.duration);
  if (session.isInProgress) {
    return l10n.inProgressDuration(duration);
  }
  return duration;
}

String _diaperValue(AppLocalizations l10n, Diaper diaper) {
  return switch (diaper.kind) {
    DiaperKind.wet => l10n.wet,
    DiaperKind.dirty => l10n.dirty,
    DiaperKind.both => l10n.wetAndDirty,
  };
}

String _weightValue(AppLocalizations l10n, WeightEntry entry) {
  final subject = switch (entry.subject) {
    WeightSubject.baby => l10n.baby,
    WeightSubject.mother => l10n.mother,
  };
  return l10n.weightSubjectValue(subject, entry.kg.toStringAsFixed(2));
}
