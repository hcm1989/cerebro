import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/note.dart';
import '../providers/note_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';

class _SelectedNotesDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => startOfLocalDay(DateTime.now());

  void previous() {
    state = startOfLocalDay(state.subtract(const Duration(days: 1)));
  }

  void next() {
    final candidate = startOfLocalDay(state.add(const Duration(days: 1)));
    if (candidate.isAfter(startOfLocalDay(DateTime.now()))) return;
    state = candidate;
  }
}

final _selectedNotesDayProvider =
    NotifierProvider<_SelectedNotesDayNotifier, DateTime>(
      _SelectedNotesDayNotifier.new,
    );

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = ref.watch(_selectedNotesDayProvider);
    final notes = ref
        .watch(noteListProvider)
        .where((note) => isSameLocalDay(note.date, day))
        .toList();
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final tapSize = night ? 64.0 : 56.0;
    final today = startOfLocalDay(DateTime.now());
    final isToday = !day.isBefore(today) && !day.isAfter(today);
    final dateLabel = DateFormat.yMMMd(locale).format(day);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notes)),
      floatingActionButton: SizedBox(
        height: tapSize,
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/notes/new'),
          icon: const Icon(Icons.add),
          label: Text(l10n.addNote),
        ),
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
                  onPressed: () =>
                      ref.read(_selectedNotesDayProvider.notifier).previous(),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    isToday ? '${l10n.today} · $dateLabel' : dateLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: Size(tapSize, tapSize),
                  ),
                  onPressed: isToday
                      ? null
                      : () =>
                            ref.read(_selectedNotesDayProvider.notifier).next(),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? EmptyState(
                    icon: Icons.note_outlined,
                    message: l10n.emptyNotesHint,
                  )
                : ListView.separated(
                    itemCount: notes.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      return _NoteTile(
                        note: notes[index],
                        minTileHeight: minTileHeight,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.note, required this.minTileHeight});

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
