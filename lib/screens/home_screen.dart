import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/appointment_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/vaccine_provider.dart';
import '../providers/weight_provider.dart';
import '../theme/app_colors.dart';
import '../utils/duration_format.dart';
import '../widgets/health_actions_sheet.dart';
import '../widgets/home_action_tile.dart';
import '../widgets/inventory_stock_row.dart';
import '../widgets/language_button.dart';
import '../widgets/next_sleep_status_card.dart';
import '../widgets/reminder_banner.dart';
import '../widgets/sync_status_chip.dart';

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
    final settings = ref.watch(themeSettingsProvider);
    final reminders = ref.watch(reminderListProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo/cerebro_icon.png',
                width: 26,
                height: 26,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.appTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: dark ? AppColors.onSurface : null,
              ),
            ),
          ],
        ),
        actions: [
          _QuietIcon(
            child: LanguageButton(
              visualDensity: VisualDensity.compact,
              iconSize: 20,
            ),
          ),
          _QuietIcon(
            tooltip: l10n.themeTooltip(_themeModeLabel(l10n, settings.mode)),
            icon: _themeModeIcon(settings.mode),
            onPressed: () {
              ref.read(themeSettingsProvider.notifier).setMode(
                _nextThemeMode(settings.mode),
              );
            },
          ),
          _QuietIcon(
            tooltip: l10n.nightModeTooltip,
            icon: settings.nightMode ? Icons.nightlight : Icons.dark_mode,
            selected: settings.nightMode,
            onPressed: () {
              ref
                  .read(themeSettingsProvider.notifier)
                  .setNightMode(!settings.nightMode);
            },
          ),
          _QuietIcon(
            tooltip: l10n.reminderSettings,
            icon: Icons.settings_outlined,
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: SyncStatusChip(),
          ),
          const SizedBox(height: 10),
          const NextSleepStatusCard(),
          const _MotherSleepHomeBanner(),
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (var i = 0; i < reminders.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              ReminderBanner(reminder: reminders[i]),
            ],
          ],
          const SizedBox(height: 16),
          const InventoryStockRow(),
          const SizedBox(height: 16),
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
              const SizedBox(width: 10),
              Expanded(
                child: HomeSecondaryItem(
                  icon: Icons.note_add_outlined,
                  label: l10n.noteLabel,
                  onTap: () => context.push('/notes/new'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HomeSecondaryItem(
                  icon: Icons.health_and_safety_outlined,
                  label: l10n.health,
                  onTap: () => showHealthActionsSheet(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuietIcon extends StatelessWidget {
  const _QuietIcon({
    this.tooltip,
    this.icon,
    this.onPressed,
    this.selected = false,
    this.child,
  });

  final String? tooltip;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool selected;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = dark ? AppColors.muted : Theme.of(context).iconTheme.color;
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
      isSelected: selected,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

class _MotherSleepHomeBanner extends ConsumerWidget {
  const _MotherSleepHomeBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appClockProvider);
    final session = inProgressMotherSleep(ref.watch(motherSleepListProvider));
    if (session == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/mother'),
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: dark
                    ? AppColors.border
                    : Theme.of(context).colorScheme.outline.withValues(
                        alpha: 0.35,
                      ),
              ),
              color: dark
                  ? const Color(0xFF1B1630)
                  : const Color(0xFF9575CD).withValues(alpha: 0.14),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.nightlight,
                      size: 18,
                      color: Color(0xFF9575CD),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${l10n.sleepingNow} · ${formatHoursMinutes(session.duration)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, letterSpacing: 0.1),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(motherSleepListProvider.notifier).wake(session);
                      },
                      child: Text(l10n.wakeUp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _themeModeLabel(AppLocalizations l10n, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => l10n.themeModeSystem,
    ThemeMode.light => l10n.themeModeLight,
    ThemeMode.dark => l10n.themeModeDark,
  };
}

ThemeMode _nextThemeMode(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return ThemeMode.light;
    case ThemeMode.light:
      return ThemeMode.dark;
    case ThemeMode.dark:
      return ThemeMode.system;
  }
}

IconData _themeModeIcon(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.system:
      return Icons.brightness_auto;
    case ThemeMode.light:
      return Icons.light_mode_outlined;
    case ThemeMode.dark:
      return Icons.dark_mode_outlined;
  }
}
