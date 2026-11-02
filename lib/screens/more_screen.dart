import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/clock_provider.dart';
import '../theme/app_colors.dart';
import '../utils/anniversary.dart';
import '../widgets/app_version_footer.dart';
import '../widgets/lumen_surface.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signedIn = ref.watch(authSessionProvider) != null;
    final baby = ref.watch(babyProfileProvider);
    final now = ref.watch(appClockProvider);
    final nextMonthiversary = baby == null
        ? null
        : l10n.nextMonthiversary(
            formatDayMonth(nextMonthiversaryDate(baby.birthDate, now)),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tabMore,
          style: const TextStyle(
            letterSpacing: 0.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Stack(
        children: [
          const AmbientBloom(),
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _Section(
                title: l10n.moreSectionBaby,
                children: [
                  _Row(
                    icon: Icons.child_care_outlined,
                    label: l10n.babyProfile,
                    subtitle: nextMonthiversary,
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
                  _Row(
                    icon: Icons.cottage_outlined,
                    label: l10n.creche,
                    onTap: () => context.push('/creche'),
                  ),
                  _Row(
                    icon: Icons.summarize_outlined,
                    label: l10n.weeklyReport,
                    onTap: () => context.push('/weekly-report'),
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
                    onTap: () =>
                        context.push(signedIn ? '/account' : '/welcome'),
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
                    label: l10n.settingsTitle,
                    onTap: () => context.push('/settings'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const AppVersionFooter(),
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
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
              color: dark
                  ? AppColors.muted
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        LumenSurface(
          radius: 18,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: dark ? AppColors.border : AppColors.lightBorder,
                  ),
                children[i],
              ],
            ],
          ),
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
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final muted = dark
        ? AppColors.muted
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                LumenIconWell(icon: icon, size: 36, iconSize: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          color: dark
                              ? AppColors.onSurface
                              : AppColors.lightText,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 20, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
