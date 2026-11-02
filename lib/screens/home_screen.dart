import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder.dart';
import '../providers/appointment_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/vaccine_provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_colors.dart';
import '../utils/age_format.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import '../widgets/baby_avatar.dart';
import '../widgets/baby_switcher_sheet.dart';
import '../widgets/creche_stock_line.dart';
import '../widgets/daily_report_sheet.dart';
import '../widgets/anniversary_card.dart';
import '../widgets/home_action_tile.dart';
import '../widgets/home_sleep_status_card.dart';
import '../widgets/inventory_stock_row.dart';
import '../widgets/language_button.dart';
import '../widgets/lumen_surface.dart';
import '../widgets/reminder_banner.dart';

/// One-shot + change listener; Home stays mounted in the shell indexed stack.
final _homeNotificationSyncProvider = Provider<void>((ref) {
  ref.listen(reminderListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(reminderSettingsProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(feedingListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(medicationListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(weightListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(vaccineListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(appointmentListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(sleepListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  ref.listen(babyListProvider, (_, _) {
    _syncHomeNotifications(ref);
  });
  Future<void>.microtask(() => _syncHomeNotifications(ref));
});

void _syncHomeNotifications(Ref ref) {
  unawaited(_syncHomeNotificationsAsync(ref));
}

Future<void> _syncHomeNotificationsAsync(Ref ref) async {
  try {
    await ref.read(reminderSyncProvider).scheduleFromState();
  } catch (_) {}
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(_homeNotificationSyncProvider);
    final l10n = AppLocalizations.of(context);
    final feedingReminder = ref.watch(reminderListProvider).where((reminder) {
      return reminder.kind == ReminderKind.feedingDue;
    }).firstOrNull;
    final dark = ref.watch(themeSettingsProvider).mode != ThemeMode.light;
    final now = ref.watch(appClockProvider);

    final profile = ref.watch(babyProfileProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: _HomeBabyTitle(
          dark: dark,
          name: babyFirstName(profile?.name ?? '', l10n.baby),
          photoPath: profile?.photoPath,
          appTitle: l10n.appTitle,
          onTap: () => onHomeBabyTap(context, ref),
        ),
        actions: [
          _QuietIcon(
            child: LanguageButton(
              visualDensity: VisualDensity.compact,
              iconSize: 20,
            ),
          ),
          _QuietIcon(
            tooltip: l10n.themeTooltip(
              dark ? l10n.themeModeDark : l10n.themeModeLight,
            ),
            icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            onPressed: () {
              ref.read(themeSettingsProvider.notifier).toggleBrightness();
            },
          ),
          _QuietIcon(
            tooltip: l10n.reminderSettings,
            icon: Icons.settings_outlined,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Stack(
        children: [
          const AmbientBloom(),
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _AgeFilament(),
              const SizedBox(height: 14),
              if (feedingReminder != null) ...[
                ReminderBanner(reminder: feedingReminder),
                const SizedBox(height: 10),
              ],
              const HomeSleepStatusCard(),
              const AnniversaryCard(),
              const InventoryStockRow(),
              const CrecheStockLine(),
              if (now.hour >= 20)
                TodaySummaryCard(
                  onTap: () => showDailyReportSheet(
                    context: context,
                    day: startOfLocalDay(now),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: HomeActionTile(
                      icon: Icons.restaurant_outlined,
                      label: l10n.feeding,
                      onTap: () => context.push('/feeding'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: HomeActionTile(
                      icon: Icons.bedtime_outlined,
                      label: l10n.sleep,
                      onTap: () => context.push('/sleep'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: HomeActionTile(
                      icon: Icons.baby_changing_station,
                      label: l10n.diaper,
                      onTap: () => context.push('/diaper'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: HomeActionTile(
                      icon: Icons.monitor_weight_outlined,
                      label: l10n.weight,
                      onTap: () => context.push('/weight'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: HomeSecondaryItem(
                      icon: Icons.water_drop_outlined,
                      label: l10n.water,
                      onTap: () => context.push('/water'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HomeSecondaryItem(
                      icon: Icons.note_add_outlined,
                      label: l10n.noteLabel,
                      onTap: () => context.push('/notes/new'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HomeSecondaryItem(
                      icon: Icons.health_and_safety_outlined,
                      label: l10n.health,
                      onTap: () => context.push('/medication'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HomeSecondaryItem(
                      icon: Icons.visibility_outlined,
                      label: l10n.sleepCuesShort,
                      onTap: () => context.push('/sleep-cue'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgeFilament extends ConsumerWidget {
  const _AgeFilament();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final age = ref.watch(babyAgeProvider);
    final accent = dark ? AppColors.accent : AppColors.lightNavSelected;
    final muted = dark ? AppColors.muted : AppColors.lightMuted;
    final value = age == null
        ? l10n.addBabyProfile
        : formatChronologicalAge(l10n, age);
    final corrected = age == null ? null : formatCorrectedAge(l10n, age);

    return LumenSurface(
      onTap: () => context.push('/baby'),
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: dark ? 0.85 : 0.35),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            (age == null ? l10n.babyProfile : l10n.ageLabel).toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              corrected == null ? value : '$value · $corrected',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: dark ? AppColors.onSurface : AppColors.lightText,
              ),
            ),
          ),
          Icon(Icons.chevron_right, size: 20, color: muted),
        ],
      ),
    );
  }
}

class _HomeBabyTitle extends StatelessWidget {
  const _HomeBabyTitle({
    required this.dark,
    required this.name,
    required this.photoPath,
    required this.appTitle,
    required this.onTap,
  });

  final bool dark;
  final String name;
  final String? photoPath;
  final String appTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = dark ? AppColors.muted : AppColors.lightMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          BabyAvatar(name: name, photoPath: photoPath, radius: 16),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: dark ? AppColors.onSurface : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuietIcon extends StatelessWidget {
  const _QuietIcon({this.tooltip, this.icon, this.onPressed, this.child});

  final String? tooltip;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = dark ? AppColors.muted : AppColors.lightMuted;
    if (child != null) {
      return IconTheme(
        data: IconThemeData(color: color, size: 20),
        child: child!,
      );
    }
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 20,
      color: color,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}
