import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/mother_sleep.dart';
import '../models/mother_walk.dart';
import '../models/note.dart';
import '../models/sleep_session.dart';
import '../models/symptom.dart';
import '../models/timeline_entry.dart';
import '../models/weight_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/daily_summary_provider.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/mother_walk_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/symptom_provider.dart';
import '../providers/sync_meta_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/water_provider.dart';
import '../providers/weight_provider.dart';
import '../services/attribution.dart';
import '../utils/date_utils.dart';
import '../utils/duration_format.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/empty_state.dart';

final _minHistoryDay = DateTime(2020, 1, 1);

class _SelectedHistoryDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => startOfLocalDay(DateTime.now());

  void previous() {
    select(state.subtract(const Duration(days: 1)));
  }

  void next() {
    select(state.add(const Duration(days: 1)));
  }

  void select(DateTime day) {
    var selected = startOfLocalDay(day);
    final min = startOfLocalDay(_minHistoryDay);
    final max = startOfLocalDay(DateTime.now());
    if (selected.isBefore(min)) selected = min;
    if (selected.isAfter(max)) selected = max;
    state = selected;
  }
}

final _selectedHistoryDayProvider =
    NotifierProvider<_SelectedHistoryDayNotifier, DateTime>(
      _SelectedHistoryDayNotifier.new,
    );

class DailyHistoryScreen extends ConsumerWidget {
  const DailyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = ref.watch(_selectedHistoryDayProvider);
    final entries = timelineForLocalDay(
      day,
      feedings: ref.watch(feedingListProvider),
      sleeps: ref.watch(sleepListProvider),
      diapers: ref.watch(diaperListProvider),
      weights: ref.watch(weightListProvider),
      waters: ref.watch(waterListProvider),
      symptoms: ref.watch(symptomListProvider),
      medications: ref.watch(medicationListProvider),
      walks: ref.watch(motherWalkListProvider),
      motherSleeps: ref.watch(motherSleepListProvider),
    );
    final notes = [
      for (final note in ref.watch(noteListProvider))
        if (isInLocalDayRange(note.date, day)) note,
    ];
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 48.0;
    final tapSize = night ? 64.0 : 56.0;
    final today = startOfLocalDay(DateTime.now());
    final isToday = isSameLocalDay(day, today);
    final atMin = !day.isAfter(startOfLocalDay(_minHistoryDay));
    final dateLabel = isToday
        ? l10n.today
        : DateFormat.yMMMd(locale).format(day.toLocal());
    final summary = ref.watch(dailySummaryForDayProvider(day));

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: Size(tapSize, tapSize),
                  ),
                  onPressed: atMin
                      ? null
                      : () => ref
                            .read(_selectedHistoryDayProvider.notifier)
                            .previous(),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Tooltip(
                    message: l10n.selectDay,
                    child: InkWell(
                      onTap: () => _pickHistoryDay(context, ref, day, today),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: tapSize),
                        child: Center(
                          child: Text(
                            dateLabel,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: Size(tapSize, tapSize),
                  ),
                  onPressed: isToday
                      ? null
                      : () => ref
                            .read(_selectedHistoryDayProvider.notifier)
                            .next(),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: DailySummaryCard(summary: summary, title: dateLabel),
          ),
          Expanded(
            child: entries.isEmpty && notes.isEmpty
                ? EmptyState(
                    icon: Icons.inbox_outlined,
                    message: l10n.emptyRecordsThisDay,
                  )
                : ListView(
                    children: [
                      for (final entry in entries) ...[
                        _TimelineTile(
                          entry: entry,
                          minTileHeight: minTileHeight,
                          onOpen: () => context.push(_editPathFor(entry)),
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
          ),
        ],
      ),
    );
  }

  Future<void> _pickHistoryDay(
    BuildContext context,
    WidgetRef ref,
    DateTime selected,
    DateTime today,
  ) async {
    final firstDate = startOfLocalDay(_minHistoryDay);
    var initialDate = startOfLocalDay(selected);
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(today)) initialDate = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: today,
    );
    if (picked == null) return;
    ref
        .read(_selectedHistoryDayProvider.notifier)
        .select(startOfLocalDay(picked));
  }
}

class _TimelineTile extends ConsumerWidget {
  const _TimelineTile({
    required this.entry,
    required this.minTileHeight,
    required this.onOpen,
  });

  final TimelineEntry entry;
  final double minTileHeight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final visual = _visualFor(l10n, entry);
    final author = _authorFor(ref, l10n, _recordIdFor(entry));
    final subtitle = author == null
        ? visual.value
        : '${visual.value} · $author';
    return ListTile(
      minTileHeight: minTileHeight,
      onTap: onOpen,
      leading: Icon(visual.icon, color: visual.color),
      title: Text(visual.label),
      subtitle: Text(subtitle),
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

class _HistoryNoteTile extends ConsumerWidget {
  const _HistoryNoteTile({required this.note, required this.minTileHeight});

  final Note note;
  final double minTileHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final linkLabel = switch (note.linkedKind) {
      NoteLinkKind.none => null,
      NoteLinkKind.feeding => l10n.feeding,
      NoteLinkKind.sleep => l10n.sleep,
    };
    final author = _authorFor(ref, l10n, note.id);
    final subtitle = switch ((linkLabel, author)) {
      (null, null) => null,
      (final link?, null) => link,
      (null, final who?) => who,
      (final link?, final who?) => '$link · $who',
    };
    return ListTile(
      minTileHeight: minTileHeight,
      leading: const Icon(Icons.note),
      title: Text(note.text, maxLines: 3, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: Text(DateFormat.Hm(locale).format(note.at.toLocal())),
    );
  }
}

class _TileVisual {
  const _TileVisual({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;
}

String _recordIdFor(TimelineEntry entry) {
  return switch (entry) {
    FeedingTimelineEntry(:final feeding) => feeding.id,
    SleepTimelineEntry(:final session) => session.id,
    DiaperTimelineEntry(:final diaper) => diaper.id,
    WeightTimelineEntry(:final entry) => entry.id,
    WaterTimelineEntry(:final entry) => entry.id,
    SymptomTimelineEntry(:final symptom) => symptom.id,
    MedicationTimelineEntry(:final medication) => medication.id,
    MotherWalkTimelineEntry(:final walk) => walk.id,
    MotherSleepTimelineEntry(:final session) => session.id,
  };
}

String? _authorFor(WidgetRef ref, AppLocalizations l10n, String recordId) {
  final meta = ref.watch(
    syncMetaListProvider.select((list) {
      for (final item in list) {
        if (item.id == recordId) return item;
      }
      return null;
    }),
  );
  final user = ref.watch(authSessionProvider);
  return Attribution.youLabelFor(
    createdByName: meta?.createdByName ?? '',
    createdById: meta?.createdById ?? '',
    currentUserId: user?.id,
    currentUserName: Attribution.nameOf(user),
    youLabel: l10n.youLabel,
  );
}

String _editPathFor(TimelineEntry entry) {
  return switch (entry) {
    FeedingTimelineEntry(:final feeding) => '/feeding?id=${feeding.id}',
    SleepTimelineEntry(:final session) => '/sleep?id=${session.id}',
    DiaperTimelineEntry(:final diaper) => '/diaper?id=${diaper.id}',
    WeightTimelineEntry(:final entry) => '/weight?id=${entry.id}',
    WaterTimelineEntry(:final entry) => '/water?id=${entry.id}',
    SymptomTimelineEntry(:final symptom) => '/symptom?id=${symptom.id}',
    MedicationTimelineEntry(:final medication) =>
      '/medication?id=${medication.id}',
    MotherWalkTimelineEntry(:final walk) => '/mother-walk?id=${walk.id}',
    MotherSleepTimelineEntry(:final session) =>
      '/mother-sleep?id=${session.id}',
  };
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
    SymptomTimelineEntry(:final symptom) => _TileVisual(
      icon: Icons.thermostat,
      label: l10n.symptom,
      value: _symptomValue(l10n, symptom),
      color: const Color(0xFFE57373),
    ),
    MedicationTimelineEntry(:final medication) => _TileVisual(
      icon: Icons.medication,
      label: l10n.medication,
      value: _medicationValue(l10n, medication),
      color: const Color(0xFF7E57C2),
    ),
    MotherWalkTimelineEntry(:final walk) => _TileVisual(
      icon: Icons.directions_walk,
      label: l10n.walk,
      value: _walkValue(l10n, walk),
    ),
    MotherSleepTimelineEntry(:final session) => _TileVisual(
      icon: Icons.nightlight,
      label: l10n.motherSleep,
      value: _motherSleepValue(l10n, session),
      color: const Color(0xFF9575CD),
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

String _symptomValue(AppLocalizations l10n, Symptom symptom) {
  final kind = switch (symptom.kind) {
    SymptomKind.fever => l10n.fever,
    SymptomKind.colic => l10n.colic,
    SymptomKind.other => l10n.otherSymptom,
  };
  final temperatureC = symptom.temperatureC;
  if (temperatureC == null) return kind;
  return '$kind · ${_decimalText(temperatureC)} °C';
}

String _medicationValue(AppLocalizations l10n, Medication medication) {
  final unit = switch (medication.unit) {
    DoseUnit.ml => l10n.unitMl,
    DoseUnit.mg => l10n.unitMg,
    DoseUnit.drops => l10n.unitDrops,
  };
  return '${medication.name} · ${_decimalText(medication.dose)} $unit';
}

String _motherSleepValue(AppLocalizations l10n, MotherSleep session) {
  final duration = formatHoursMinutes(session.duration);
  if (session.isInProgress) {
    return l10n.inProgressDuration(duration);
  }
  return duration;
}

String _walkValue(AppLocalizations l10n, MotherWalk walk) {
  final source = walk.source == WalkSource.gps
      ? l10n.walkSourceGps
      : l10n.walkSourceManual;
  final km = walk.distanceKm.toStringAsFixed(2);
  return '${l10n.kilometers(km)} · ${formatHoursMinutes(walk.duration)} · $source';
}

String _decimalText(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
