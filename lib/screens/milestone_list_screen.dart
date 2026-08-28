import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/milestone.dart';
import '../providers/milestone_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/empty_state.dart';

class MilestoneListScreen extends ConsumerWidget {
  const MilestoneListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final milestones = ref.watch(milestoneListProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final minTileHeight = night ? 64.0 : 56.0;
    final tapSize = night ? 64.0 : 56.0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.milestones)),
      floatingActionButton: SizedBox(
        height: tapSize,
        child: FloatingActionButton.extended(
          onPressed: () => context.push('/milestone'),
          icon: const Icon(Icons.add),
          label: Text(l10n.addMilestone),
        ),
      ),
      body: milestones.isEmpty
          ? EmptyState(
              icon: Icons.emoji_events_outlined,
              message: l10n.emptyMilestones,
            )
          : ListView.separated(
              itemCount: milestones.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return _MilestoneTile(
                  milestone: milestones[index],
                  minTileHeight: minTileHeight,
                  locale: locale,
                );
              },
            ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.milestone,
    required this.minTileHeight,
    required this.locale,
  });

  final Milestone milestone;
  final double minTileHeight;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = switch (milestone.category) {
      MilestoneCategory.motor => l10n.categoryMotor,
      MilestoneCategory.social => l10n.categorySocial,
      MilestoneCategory.language => l10n.categoryLanguage,
      MilestoneCategory.other => l10n.otherSymptom,
    };
    return ListTile(
      minTileHeight: minTileHeight,
      onTap: () => context.push('/milestone?id=${milestone.id}'),
      leading: Icon(_iconFor(milestone.category)),
      title: Text(milestone.title),
      subtitle: Text(
        '$category · ${DateFormat.yMMMd(locale).format(milestone.at)}',
      ),
      trailing: Text(DateFormat.Hm(locale).format(milestone.at)),
    );
  }
}

IconData _iconFor(MilestoneCategory category) {
  return switch (category) {
    MilestoneCategory.motor => Icons.accessibility_new,
    MilestoneCategory.social => Icons.favorite_outline,
    MilestoneCategory.language => Icons.record_voice_over_outlined,
    MilestoneCategory.other => Icons.star_outline,
  };
}
