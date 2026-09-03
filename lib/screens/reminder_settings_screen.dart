import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/age_format.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(reminderSettingsProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 56.0;
    final profile = ref.watch(babyProfileProvider);
    final age = ref.watch(babyAgeProvider);
    final profileSubtitle = profile == null || age == null
        ? l10n.addBabyProfile
        : [
            if (profile.name.trim().isNotEmpty) profile.name.trim(),
            formatChronologicalAge(l10n, age),
          ].join(' · ');
    final hours = settings.feedingReminderHours.round().clamp(1, 12);
    final days = settings.weighReminderDays.clamp(1, 30);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reminderSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: tapSize,
            leading: const Icon(Icons.person),
            title: Text(l10n.account, style: const TextStyle(fontSize: 18)),
            subtitle: Text(
              ref.watch(authSessionProvider)?.email ?? l10n.accountLocalHint,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final signedIn = ref.read(authSessionProvider) != null;
              context.push(signedIn ? '/account' : '/welcome');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: tapSize,
            leading: const Icon(Icons.group),
            title: Text(l10n.family, style: const TextStyle(fontSize: 18)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/family'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: tapSize,
            leading: const Icon(Icons.child_care),
            title: Text(l10n.babyProfile, style: const TextStyle(fontSize: 18)),
            subtitle: Text(profileSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/baby'),
          ),
          const SizedBox(height: 16),
          _SettingsSwitch(
            height: tapSize,
            label: l10n.feedingReminder,
            value: settings.feedingReminderEnabled,
            onChanged: (enabled) {
              ref
                  .read(reminderSettingsProvider.notifier)
                  .setFeedingReminderEnabled(enabled);
              unawaited(_syncNotifications(ref));
            },
          ),
          const SizedBox(height: 8),
          Text(l10n.feedingReminderHours, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          _StepperRow(
            tapSize: tapSize,
            label: l10n.hoursValue('$hours'),
            onMinus: hours <= 1
                ? null
                : () {
                    ref
                        .read(reminderSettingsProvider.notifier)
                        .setFeedingReminderHours((hours - 1).toDouble());
                    unawaited(_syncNotifications(ref));
                  },
            onPlus: hours >= 12
                ? null
                : () {
                    ref
                        .read(reminderSettingsProvider.notifier)
                        .setFeedingReminderHours((hours + 1).toDouble());
                    unawaited(_syncNotifications(ref));
                  },
          ),
          const SizedBox(height: 16),
          _SettingsSwitch(
            height: tapSize,
            label: l10n.weighReminder,
            value: settings.weighReminderEnabled,
            onChanged: (enabled) {
              ref
                  .read(reminderSettingsProvider.notifier)
                  .setWeighReminderEnabled(enabled);
              unawaited(_syncNotifications(ref));
            },
          ),
          const SizedBox(height: 8),
          Text(l10n.weighReminderDays, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          _StepperRow(
            tapSize: tapSize,
            label: l10n.daysValue('$days'),
            onMinus: days <= 1
                ? null
                : () {
                    ref
                        .read(reminderSettingsProvider.notifier)
                        .setWeighReminderDays(days - 1);
                    unawaited(_syncNotifications(ref));
                  },
            onPlus: days >= 30
                ? null
                : () {
                    ref
                        .read(reminderSettingsProvider.notifier)
                        .setWeighReminderDays(days + 1);
                    unawaited(_syncNotifications(ref));
                  },
          ),
          const SizedBox(height: 16),
          _SettingsSwitch(
            height: tapSize,
            label: l10n.enableNotifications,
            value: settings.notificationsEnabled,
            onChanged: (enabled) {
              unawaited(_setNotificationsEnabled(ref, enabled));
            },
          ),
          const SizedBox(height: 24),
          Text(l10n.quietHours, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}

Future<void> _setNotificationsEnabled(WidgetRef ref, bool enabled) async {
  final notifier = ref.read(reminderSettingsProvider.notifier);
  if (!enabled) {
    notifier.setNotificationsEnabled(false);
    try {
      await ref.read(notificationServiceProvider).cancelAll();
    } catch (_) {}
    return;
  }

  var granted = false;
  try {
    granted = await ref.read(notificationServiceProvider).requestPermission();
  } catch (_) {
    granted = false;
  }
  notifier.setNotificationsEnabled(granted);
  if (granted) {
    await _syncNotifications(ref);
  }
}

Future<void> _syncNotifications(WidgetRef ref) async {
  try {
    await ref.read(reminderSyncProvider).scheduleFromState();
  } catch (_) {}
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.height,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final double height;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label, style: const TextStyle(fontSize: 18)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.tapSize,
    required this.label,
    required this.onMinus,
    required this.onPlus,
  });

  final double tapSize;
  final String label;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          style: IconButton.styleFrom(minimumSize: Size(tapSize, tapSize)),
          onPressed: onMinus,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton.filledTonal(
          style: IconButton.styleFrom(minimumSize: Size(tapSize, tapSize)),
          onPressed: onPlus,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
