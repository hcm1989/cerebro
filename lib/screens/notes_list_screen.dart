import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/note_provider.dart';
import '../utils/history_actions.dart';
import '../widgets/compact_ui.dart';
import '../widgets/empty_state.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.MMMd(locale).add_Hm();
    final notes = ref.watch(noteListProvider);

    return CompactPageScaffold(
      title: l10n.notes,
      actions: [
        IconButton(
          onPressed: () => context.push('/notes/new'),
          icon: const Icon(Icons.add),
        ),
      ],
      children: [
        if (notes.isEmpty)
          SizedBox(
            height: 180,
            child: EmptyState(
              icon: Icons.note_outlined,
              message: l10n.emptyNotesHint,
            ),
          )
        else
          for (final note in notes)
            CompactEntryRow(
              icon: Icons.note_outlined,
              title: note.text,
              subtitle: dateFormat.format(note.at),
              onEdit: () => context.push('/notes/new?id=${note.id}'),
              onDelete: () async {
                final ok = await confirmApagarRecord(context, tapSize: 48);
                if (!ok) return;
                ref.read(noteListProvider.notifier).remove(note.id);
              },
            ),
      ],
    );
  }
}
