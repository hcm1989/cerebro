import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../providers/milestone_provider.dart';
import '../providers/theme_settings_provider.dart';

class LatestMilestoneCard extends ConsumerWidget {
  const LatestMilestoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestones = ref.watch(milestoneListProvider);
    if (milestones.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 48.0;
    final latest = milestones.first;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: ListTile(
          minTileHeight: tapSize,
          leading: const Icon(Icons.emoji_events_outlined),
          title: Text(l10n.latestMilestone),
          subtitle: Text(
            '${latest.title} · ${DateFormat.yMMMd(locale).format(latest.at)}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/milestones'),
        ),
      ),
    );
  }
}
