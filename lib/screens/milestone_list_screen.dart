import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/milestone.dart';
import '../providers/milestone_provider.dart';
import '../services/photo_store.dart';
import '../utils/history_actions.dart';
import '../widgets/compact_ui.dart';
import '../widgets/empty_state.dart';

class MilestoneListScreen extends ConsumerWidget {
  const MilestoneListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.MMMd(locale);
    final milestones = ref.watch(milestoneListProvider);

    return CompactPageScaffold(
      title: l10n.milestones,
      actions: [
        IconButton(
          onPressed: () => context.push('/milestone'),
          icon: const Icon(Icons.add),
        ),
      ],
      children: [
        if (milestones.isEmpty)
          SizedBox(
            height: 180,
            child: EmptyState(
              icon: Icons.emoji_events_outlined,
              message: l10n.emptyMilestones,
            ),
          )
        else
          for (final milestone in milestones)
            CompactEntryRow(
              icon: _iconFor(milestone.category),
              title: milestone.title,
              subtitle:
                  '${_categoryLabel(l10n, milestone.category)} · ${dateFormat.format(milestone.at)}',
              onEdit: () => context.push('/milestone?id=${milestone.id}'),
              onDelete: () async {
                final ok = await confirmApagarRecord(context, tapSize: 48);
                if (!ok) return;
                await PhotoStore.deleteFile(milestone.photoPath);
                ref.read(milestoneListProvider.notifier).remove(milestone.id);
              },
            ),
      ],
    );
  }
}

String _categoryLabel(AppLocalizations l10n, MilestoneCategory category) {
  return switch (category) {
    MilestoneCategory.motor => l10n.categoryMotor,
    MilestoneCategory.social => l10n.categorySocial,
    MilestoneCategory.language => l10n.categoryLanguage,
    MilestoneCategory.other => l10n.otherSymptom,
  };
}

IconData _iconFor(MilestoneCategory category) {
  return switch (category) {
    MilestoneCategory.motor => Icons.accessibility_new,
    MilestoneCategory.social => Icons.favorite_outline,
    MilestoneCategory.language => Icons.record_voice_over_outlined,
    MilestoneCategory.other => Icons.star_outline,
  };
}
