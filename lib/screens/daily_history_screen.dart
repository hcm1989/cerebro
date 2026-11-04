import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/diaper.dart';
import '../models/feeding.dart';
import '../models/medication.dart';
import '../models/note.dart';
import '../models/symptom.dart';
import '../models/timeline_entry.dart';
import '../models/care_origin.dart';
import '../models/creche_intake.dart';
import '../providers/auth_provider.dart';
import '../providers/creche_provider.dart';
import '../providers/daily_summary_provider.dart';
import '../providers/diaper_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/mother_walk_provider.dart';
import '../providers/note_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/solid_food_provider.dart';
import '../providers/symptom_provider.dart';
import '../providers/sync_meta_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/water_provider.dart';
import '../providers/weight_provider.dart';
import '../services/attribution.dart';
import '../utils/creche_place.dart';
import '../utils/date_utils.dart';
import '../utils/duration_format.dart';
import '../utils/feeding_split.dart';
import '../utils/history_actions.dart';
import '../utils/sleep_overlap.dart';
import '../utils/solid_food_labels.dart';
import '../theme/app_colors.dart';
import '../widgets/compact_ui.dart';
import '../widgets/creche_origin_fields.dart';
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

enum _HistoryFeedFilter { all, breast, bottle, soup, fruit, solids }

class _HistoryFeedFilterNotifier extends Notifier<_HistoryFeedFilter> {
  @override
  _HistoryFeedFilter build() => _HistoryFeedFilter.all;

  void select(_HistoryFeedFilter filter) => state = filter;
}

final _historyFeedFilterProvider =
    NotifierProvider<_HistoryFeedFilterNotifier, _HistoryFeedFilter>(
      _HistoryFeedFilterNotifier.new,
    );

class _HistoryPlaceFilterNotifier extends Notifier<HistoryPlace> {
  @override
  HistoryPlace build() => HistoryPlace.all;

  void select(HistoryPlace place) => state = place;
}

final _historyPlaceFilterProvider =
    NotifierProvider<_HistoryPlaceFilterNotifier, HistoryPlace>(
      _HistoryPlaceFilterNotifier.new,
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
      solids: ref.watch(solidFoodListProvider),
      intakes: ref.watch(crecheIntakeListProvider),
    );
    final origins = ref.watch(careOriginListProvider);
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
    final filter = ref.watch(_historyFeedFilterProvider);
    final place = ref.watch(_historyPlaceFilterProvider);
    final chipHeight = night ? 56.0 : 44.0;
    final placeCounts = countCarePlaces([
      for (final entry in entries)
        if (countsInPlaceSplit(entry)) _entryIsCreche(entry, origins),
      for (final note in notes) careOriginFor(origins, note.id) != null,
    ]);
    final visibleEntries = [
      for (final entry in entries)
        if (_matchesFeedFilter(entry, filter) &&
            matchesHistoryPlace(
              isCreche: _entryIsCreche(entry, origins),
              place: place,
            ))
          entry,
    ];
    final visibleNotes = filter == _HistoryFeedFilter.all
        ? [
            for (final note in notes)
              if (matchesHistoryPlace(
                isCreche: careOriginFor(origins, note.id) != null,
                place: place,
              ))
                note,
          ]
        : const <Note>[];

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            onTap: () =>
                                _pickHistoryDay(context, ref, day, today),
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: DailySummaryCard(summary: summary),
                ),
                if (placeCounts.hasCreche)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      l10n.crecheSummary(placeCounts.home, placeCounts.creche),
                      style: TextStyle(
                        fontSize: 13,
                        color: night ? AppColors.muted : AppColors.lightMuted,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _PlaceFilterBar(
                    place: place,
                    minHeight: chipHeight,
                    onSelected: (next) => ref
                        .read(_historyPlaceFilterProvider.notifier)
                        .select(next),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _FeedFilterBar(
                    filter: filter,
                    minHeight: chipHeight,
                    onSelected: (next) => ref
                        .read(_historyFeedFilterProvider.notifier)
                        .select(next),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: visibleEntries.isEmpty && visibleNotes.isEmpty
                ? EmptyState(
                    icon: Icons.inbox_outlined,
                    message:
                        filter == _HistoryFeedFilter.all &&
                            place == HistoryPlace.all
                        ? l10n.emptyRecordsThisDay
                        : l10n.historyFilterEmpty,
                  )
                : ListView(
                    primary: false,
                    padding: EdgeInsets.zero,
                    children: [
                      for (final entry in visibleEntries) ...[
                        _TimelineTile(
                          entry: entry,
                          creche: _entryIsCreche(entry, origins),
                          minTileHeight: minTileHeight,
                          tapSize: tapSize,
                          onOpen: () => context.push(_editPathFor(entry)),
                        ),
                        const Divider(height: 1),
                      ],
                      if (visibleNotes.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            l10n.notes,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        for (final note in visibleNotes)
                          _HistoryNoteTile(
                            note: note,
                            creche: careOriginFor(origins, note.id) != null,
                            minTileHeight: minTileHeight,
                            tapSize: tapSize,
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

bool _rowInsideSleep(WidgetRef ref, TimelineEntry entry) {
  if (entry is MotherWalkTimelineEntry || entry is MotherSleepTimelineEntry) {
    return false;
  }
  final ignoreId = entry is SleepTimelineEntry ? entry.session.id : null;
  return sleepContaining(
        entry.at,
        ref.watch(sleepListProvider),
        DateTime.now(),
        ignoreId: ignoreId,
      ) !=
      null;
}

Widget? _historySubtitle(
  BuildContext context, {
  required String? text,
  required bool insideSleep,
  required String insideLabel,
}) {
  final line = text == null || text.isEmpty
      ? null
      : Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  if (!insideSleep) return line;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final warning = Text(
    insideLabel,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: dark ? const Color(0xFFFFC46B) : const Color(0xFF9A3412),
    ),
  );
  if (line == null) return warning;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [line, warning],
  );
}

class _TimelineTile extends ConsumerWidget {
  const _TimelineTile({
    required this.entry,
    required this.creche,
    required this.minTileHeight,
    required this.tapSize,
    required this.onOpen,
  });

  final TimelineEntry entry;
  final bool creche;
  final double minTileHeight;
  final double tapSize;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final visual = _visualFor(l10n, entry);
    final author = _authorFor(ref, l10n, _recordIdFor(entry));
    final subtitle = visual.value.isNotEmpty ? visual.value : author;
    final insideSleep = _rowInsideSleep(ref, entry);
    final id = _recordIdFor(entry);
    return Dismissible(
      key: ValueKey('history-$id'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmApagarRecord(context, tapSize: tapSize),
      onDismissed: (_) {
        final origin = deleteTimelineEntry(ref, entry);
        showRecordDeletedSnackBar(
          context,
          onUndo: () => restoreTimelineEntry(ref, entry, origin: origin),
        );
      },
      background: ColoredBox(
        color: Theme.of(context).colorScheme.error,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.apagar,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      child: ListTile(
        minTileHeight: minTileHeight,
        leading: Icon(visual.icon, color: visual.color, size: 22),
        title: Row(
          children: [
            Flexible(
              child: Text(
                visual.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, letterSpacing: 0.15),
              ),
            ),
            if (creche) ...[
              const SizedBox(width: 6),
              const CrecheTag(),
            ],
          ],
        ),
        subtitle: _historySubtitle(
          context,
          text: subtitle,
          insideSleep: insideSleep,
          insideLabel: l10n.insideSleep,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.Hm(locale).format(entry.at.toLocal()),
              style: const TextStyle(fontSize: 13, letterSpacing: 0.1),
            ),
            IconButton(
              tooltip: l10n.edit,
              style: IconButton.styleFrom(minimumSize: Size(tapSize, tapSize)),
              icon: Icon(
                Icons.edit_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: onOpen,
            ),
            IconButton(
              tooltip: l10n.apagar,
              style: IconButton.styleFrom(minimumSize: Size(tapSize, tapSize)),
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error
                    .withValues(alpha: 0.85),
              ),
              onPressed: () => _deleteEntry(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteEntry(BuildContext context, WidgetRef ref) async {
    final ok = await confirmApagarRecord(context, tapSize: tapSize);
    if (!ok || !context.mounted) return;
    final origin = deleteTimelineEntry(ref, entry);
    showRecordDeletedSnackBar(
      context,
      onUndo: () => restoreTimelineEntry(ref, entry, origin: origin),
    );
  }
}

class _HistoryNoteTile extends ConsumerWidget {
  const _HistoryNoteTile({
    required this.note,
    required this.creche,
    required this.minTileHeight,
    required this.tapSize,
  });

  final Note note;
  final bool creche;
  final double minTileHeight;
  final double tapSize;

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
    final insideSleep =
        sleepContaining(
          note.at,
          ref.watch(sleepListProvider),
          DateTime.now(),
        ) !=
        null;
    final subtitle = switch ((linkLabel, author)) {
      (null, null) => null,
      (final link?, null) => link,
      (null, final who?) => who,
      (final link?, final who?) => '$link · $who',
    };
    return Dismissible(
      key: ValueKey('history-note-${note.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmApagarRecord(context, tapSize: tapSize),
      onDismissed: (_) {
        final origin = deleteNoteRecord(ref, note);
        showRecordDeletedSnackBar(
          context,
          onUndo: () => restoreNoteRecord(ref, note, origin: origin),
        );
      },
      background: ColoredBox(
        color: Theme.of(context).colorScheme.error,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.apagar,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      child: ListTile(
        minTileHeight: minTileHeight,
        leading: const Icon(Icons.note),
        title: Row(
          children: [
            Expanded(
              child: Text(
                note.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (creche) ...[
              const SizedBox(width: 6),
              const CrecheTag(),
            ],
          ],
        ),
        subtitle: _historySubtitle(
          context,
          text: subtitle,
          insideSleep: insideSleep,
          insideLabel: l10n.insideSleep,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(DateFormat.Hm(locale).format(note.at.toLocal())),
            IconButton(
              tooltip: l10n.apagar,
              style: IconButton.styleFrom(minimumSize: Size(tapSize, tapSize)),
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error
                    .withValues(alpha: 0.85),
              ),
              onPressed: () => _deleteNote(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteNote(BuildContext context, WidgetRef ref) async {
    final ok = await confirmApagarRecord(context, tapSize: tapSize);
    if (!ok || !context.mounted) return;
    final origin = deleteNoteRecord(ref, note);
    showRecordDeletedSnackBar(
      context,
      onUndo: () => restoreNoteRecord(ref, note, origin: origin),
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
    SolidFoodTimelineEntry(:final food) => food.id,
    CrecheIntakeTimelineEntry(:final intake) => intake.id,
  };
}

bool _entryIsCreche(TimelineEntry entry, List<CareOrigin> origins) {
  if (entry is CrecheIntakeTimelineEntry) return true;
  return careOriginFor(origins, _recordIdFor(entry)) != null;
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
    SolidFoodTimelineEntry(:final food) => '/solid?id=${food.id}',
    CrecheIntakeTimelineEntry() => '/creche',
  };
}

_TileVisual _visualFor(AppLocalizations l10n, TimelineEntry entry) {
  return switch (entry) {
    FeedingTimelineEntry(:final feeding) => _feedingVisual(l10n, feeding),
    SleepTimelineEntry(:final session) => _TileVisual(
      icon: Icons.bedtime_outlined,
      label: l10n.sleep,
      value: formatHoursMinutes(session.duration),
    ),
    DiaperTimelineEntry(:final diaper) => _TileVisual(
      icon: Icons.baby_changing_station,
      label: l10n.diaper,
      value: _diaperValue(l10n, diaper),
    ),
    WeightTimelineEntry(:final entry) => _TileVisual(
      icon: Icons.monitor_weight_outlined,
      label: l10n.weight,
      value: entry.kg.toStringAsFixed(1),
    ),
    WaterTimelineEntry(:final entry) => _TileVisual(
      icon: Icons.water_drop_outlined,
      label: l10n.water,
      value: '${entry.ml}',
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
      value: walk.distanceKm.toStringAsFixed(1),
    ),
    MotherSleepTimelineEntry(:final session) => _TileVisual(
      icon: Icons.nightlight,
      label: l10n.motherSleep,
      value: formatHoursMinutes(session.duration),
      color: const Color(0xFF9575CD),
    ),
    SolidFoodTimelineEntry(:final food) => _TileVisual(
      icon: Icons.rice_bowl_outlined,
      label: food.food,
      value: solidHistorySubtitle(l10n, food),
    ),
    CrecheIntakeTimelineEntry(:final intake) => _TileVisual(
      icon: Icons.cottage_outlined,
      label: l10n.crecheIntake,
      value: _intakeValue(l10n, intake),
    ),
  };
}

String _intakeValue(AppLocalizations l10n, CrecheIntake intake) {
  if (intake.dayNotes.isNotEmpty) return intake.dayNotes;
  if (intake.nightSleep.isNotEmpty) return intake.nightSleep;
  return switch (intake.lastFeedKind) {
    CrecheFeedKind.breast => l10n.breast,
    CrecheFeedKind.bottle => l10n.bottle,
    CrecheFeedKind.solid => l10n.solids,
  };
}

_TileVisual _feedingVisual(AppLocalizations l10n, Feeding feeding) {
  final label = feedingHistoryLabel(feeding);
  return _TileVisual(
    icon: Icons.restaurant_outlined,
    label: switch (label.kind) {
      FeedingKind.breast => l10n.breast,
      FeedingKind.bottle => l10n.bottle,
      FeedingKind.soup => l10n.soup,
      FeedingKind.fruit => l10n.fruit,
    },
    value: _feedingSubtitle(l10n, label),
  );
}

String _feedingSubtitle(AppLocalizations l10n, FeedingHistoryLabel label) {
  final side = label.side;
  if (side != null) {
    return switch (side) {
      BreastSide.left => l10n.left,
      BreastSide.right => l10n.right,
      BreastSide.both => l10n.both,
      BreastSide.none => '',
    };
  }
  if (label.kind == FeedingKind.fruit) {
    final name = label.note ?? '';
    final pieces = label.pieces;
    if (name.isNotEmpty && pieces != null) {
      return '$name · ${l10n.fruitPieces(pieces)}';
    }
    if (pieces != null) return l10n.fruitPieces(pieces);
    return name;
  }
  final ml = label.milliliters;
  if (ml == null) return '';
  return l10n.milliliters(ml);
}

bool _matchesFeedFilter(TimelineEntry entry, _HistoryFeedFilter filter) {
  return switch (filter) {
    _HistoryFeedFilter.all => true,
    _HistoryFeedFilter.breast =>
      entry is FeedingTimelineEntry && entry.feeding.kind == FeedingKind.breast,
    _HistoryFeedFilter.bottle =>
      entry is FeedingTimelineEntry && entry.feeding.kind == FeedingKind.bottle,
    _HistoryFeedFilter.soup =>
      entry is FeedingTimelineEntry && entry.feeding.kind == FeedingKind.soup,
    _HistoryFeedFilter.fruit =>
      entry is FeedingTimelineEntry && entry.feeding.kind == FeedingKind.fruit,
    _HistoryFeedFilter.solids => entry is SolidFoodTimelineEntry,
  };
}

class _PlaceFilterBar extends StatelessWidget {
  const _PlaceFilterBar({
    required this.place,
    required this.minHeight,
    required this.onSelected,
  });

  final HistoryPlace place;
  final double minHeight;
  final ValueChanged<HistoryPlace> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CompactEqualChips(
      children: [
        CompactChoiceChip(
          label: l10n.crecheHome,
          selected: place == HistoryPlace.home,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(HistoryPlace.home),
        ),
        CompactChoiceChip(
          label: l10n.creche,
          selected: place == HistoryPlace.creche,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(HistoryPlace.creche),
        ),
        CompactChoiceChip(
          label: l10n.historyFilterAll,
          selected: place == HistoryPlace.all,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(HistoryPlace.all),
        ),
      ],
    );
  }
}

class _FeedFilterBar extends StatelessWidget {
  const _FeedFilterBar({
    required this.filter,
    required this.minHeight,
    required this.onSelected,
  });

  final _HistoryFeedFilter filter;
  final double minHeight;
  final ValueChanged<_HistoryFeedFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CompactEqualChips(
      children: [
        CompactChoiceChip(
          label: l10n.historyFilterAll,
          selected: filter == _HistoryFeedFilter.all,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.all),
        ),
        CompactChoiceChip(
          label: l10n.breast,
          selected: filter == _HistoryFeedFilter.breast,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.breast),
        ),
        CompactChoiceChip(
          label: l10n.bottle,
          selected: filter == _HistoryFeedFilter.bottle,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.bottle),
        ),
        CompactChoiceChip(
          label: l10n.soup,
          selected: filter == _HistoryFeedFilter.soup,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.soup),
        ),
        CompactChoiceChip(
          label: l10n.fruit,
          selected: filter == _HistoryFeedFilter.fruit,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.fruit),
        ),
        CompactChoiceChip(
          label: l10n.solids,
          selected: filter == _HistoryFeedFilter.solids,
          fillWidth: true,
          minHeight: minHeight,
          onSelected: () => onSelected(_HistoryFeedFilter.solids),
        ),
      ],
    );
  }
}

String _diaperValue(AppLocalizations l10n, Diaper diaper) {
  return switch (diaper.kind) {
    DiaperKind.wet => l10n.wet,
    DiaperKind.dirty => l10n.dirty,
    DiaperKind.both => l10n.wetAndDirty,
  };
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

String _decimalText(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
