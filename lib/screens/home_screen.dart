import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/appointment_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/daily_summary_provider.dart';
import '../providers/feeding_provider.dart';
import '../providers/mother_sleep_provider.dart';
import '../providers/medication_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/vaccine_provider.dart';
import '../providers/weight_provider.dart';
import '../widgets/baby_age_card.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/language_button.dart';
import '../utils/duration_format.dart';
import '../widgets/large_action_button.dart';
import '../widgets/latest_milestone_card.dart';
import '../widgets/next_care_card.dart';
import '../widgets/prediction_card.dart';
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
    final summary = ref.watch(dailySummaryProvider);
    final settings = ref.watch(themeSettingsProvider);
    final reminders = ref.watch(reminderListProvider);
    final night = settings.nightMode;
    final secondaryHeight = night ? 64.0 : 48.0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo/cerebro_icon.png',
                width: 32,
                height: 32,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          const LanguageButton(),
          IconButton(
            tooltip: l10n.themeTooltip(_themeModeLabel(l10n, settings.mode)),
            icon: Icon(_themeModeIcon(settings.mode)),
            onPressed: () {
              ref.read(themeSettingsProvider.notifier).setMode(
                _nextThemeMode(settings.mode),
              );
            },
          ),
          IconButton(
            tooltip: l10n.nightModeTooltip,
            isSelected: settings.nightMode,
            icon: const Icon(Icons.dark_mode),
            selectedIcon: const Icon(Icons.nightlight),
            onPressed: () {
              ref
                  .read(themeSettingsProvider.notifier)
                  .setNightMode(!settings.nightMode);
            },
          ),
          IconButton(
            tooltip: l10n.reminderSettings,
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: SyncStatusChip(),
          ),
          const SizedBox(height: 8),
          const BabyAgeCard(),
          const SizedBox(height: 16),
          DailySummaryCard(summary: summary),
          const _MotherSleepHomeBanner(),
          const SizedBox(height: 16),
          const PredictionCard(),
          const LatestMilestoneCard(),
          const NextCareCard(),
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (var i = 0; i < reminders.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              ReminderBanner(reminder: reminders[i]),
            ],
          ],
          const SizedBox(height: 16),
          LargeActionButton(
            icon: Icons.restaurant,
            label: l10n.feeding,
            backgroundColor: night ? const Color(0xFFFFB74D) : null,
            foregroundColor: night ? const Color(0xFF3E1F00) : null,
            onPressed: () => context.push('/feeding'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.bedtime,
            label: l10n.sleep,
            backgroundColor: night ? const Color(0xFF64B5F6) : null,
            foregroundColor: night ? const Color(0xFF00344F) : null,
            onPressed: () => context.push('/sleep'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.baby_changing_station,
            label: l10n.diaper,
            backgroundColor: night ? const Color(0xFF80CBC4) : null,
            foregroundColor: night ? const Color(0xFF00332E) : null,
            onPressed: () => context.push('/diaper'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.monitor_weight,
            label: l10n.weight,
            onPressed: () => context.push('/weight'),
          ),
          const SizedBox(height: 10),
          LargeActionButton(
            icon: Icons.water_drop,
            label: l10n.water,
            onPressed: () => context.push('/water'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: night,
            label: l10n.addNote,
            onPressed: () => context.push('/notes/new'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: night,
            label: l10n.addSymptom,
            onPressed: () => context.push('/symptom'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: night,
            label: l10n.addMedication,
            onPressed: () => context.push('/medication'),
          ),
          const SizedBox(height: 20),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.health,
            onPressed: () => context.push('/health'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.account,
            onPressed: () {
              final signedIn = ref.read(authSessionProvider) != null;
              context.push(signedIn ? '/account' : '/welcome');
            },
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.family,
            onPressed: () => context.push('/family'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.profile,
            onPressed: () => context.push('/baby'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.growth,
            onPressed: () => context.push('/growth'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.milestones,
            onPressed: () => context.push('/milestones'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.vaccinesAndAppointments,
            onPressed: () => context.push('/care'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.mother,
            onPressed: () => context.push('/mother'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.todaysHistory,
            onPressed: () => context.go('/history'),
          ),
          const SizedBox(height: 10),
          _SecondaryHomeButton(
            height: secondaryHeight,
            nightFilled: false,
            label: l10n.statistics,
            onPressed: () => context.go('/stats'),
          ),
        ],
      ),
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
    final night = ref.watch(themeSettingsProvider).nightMode;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        color: night
            ? const Color(0xFF2A1B3D)
            : const Color(0xFF9575CD).withValues(alpha: 0.18),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: night ? 64 : 0),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            leading: const Icon(Icons.nightlight, color: Color(0xFF9575CD)),
            title: Text(l10n.sleepingNow),
            subtitle: Text(
              '${l10n.motherSleep} · ${formatHoursMinutes(session.duration)}',
            ),
            trailing: TextButton(
              onPressed: () {
                ref.read(motherSleepListProvider.notifier).wake(session);
              },
              child: Text(l10n.wakeUp),
            ),
            onTap: () => context.push('/mother'),
          ),
        ),
      ),
    );
  }
}

class _SecondaryHomeButton extends StatelessWidget {
  const _SecondaryHomeButton({
    required this.height,
    required this.nightFilled,
    required this.label,
    required this.onPressed,
  });

  final double height;
  final bool nightFilled;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: nightFilled
          ? FilledButton(onPressed: onPressed, child: Text(label))
          : OutlinedButton(onPressed: onPressed, child: Text(label)),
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
      return Icons.light_mode;
    case ThemeMode.dark:
      return Icons.dark_mode_outlined;
  }
}
