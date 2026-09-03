import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(authSessionProvider) != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tabMore,
          style: const TextStyle(letterSpacing: 0.2, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Section(
            title: l10n.moreSectionBaby,
            children: [
              _Row(
                icon: Icons.child_care_outlined,
                label: l10n.babyProfile,
                onTap: () => context.push('/baby'),
              ),
              _Row(
                icon: Icons.show_chart,
                label: l10n.growth,
                onTap: () => context.push('/growth'),
              ),
              _Row(
                icon: Icons.vaccines_outlined,
                label: l10n.vaccinesAndAppointments,
                onTap: () => context.push('/care'),
              ),
              _Row(
                icon: Icons.emoji_events_outlined,
                label: l10n.milestones,
                onTap: () => context.push('/milestones'),
              ),
              _Row(
                icon: Icons.inventory_2_outlined,
                label: l10n.stock,
                onTap: () => context.push('/stock'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Section(
            title: l10n.moreSectionMother,
            children: [
              _Row(
                icon: Icons.favorite_outline,
                label: l10n.mother,
                onTap: () => context.push('/mother'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Section(
            title: l10n.moreSectionAccount,
            children: [
              _Row(
                icon: Icons.person_outline,
                label: l10n.account,
                onTap: () => context.push(signedIn ? '/account' : '/welcome'),
              ),
              _Row(
                icon: Icons.group_outlined,
                label: l10n.family,
                onTap: () => context.push('/family'),
              ),
              _Row(
                icon: Icons.note_outlined,
                label: l10n.notesTitle,
                onTap: () => context.push('/notes'),
              ),
              _Row(
                icon: Icons.settings_outlined,
                label: l10n.reminderSettings,
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
              color: dark
                  ? AppColors.muted
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: dark
                ? AppColors.surface
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dark
                  ? AppColors.border
                  : Theme.of(context).colorScheme.outline.withValues(alpha: 0.28),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      minTileHeight: 52,
      leading: Icon(
        icon,
        color: dark ? AppColors.accent : Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: dark
            ? AppColors.muted
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
