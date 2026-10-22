import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder_settings.dart';
import '../providers/auth_provider.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../theme/app_colors.dart';
import '../utils/age_format.dart';
import '../utils/night_quiet_window.dart';
import '../widgets/app_version_footer.dart';
import '../widgets/compact_ui.dart';
import '../widgets/lumen_surface.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(reminderSettingsProvider);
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
    final window = ref.watch(nightQuietWindowProvider);
    final email = ref.watch(authSessionProvider)?.email;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Stack(
        children: [
          const AmbientBloom(),
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _Section(
                title: l10n.moreSectionAccount,
                children: [
                  _LinkRow(
                    label: l10n.account,
                    subtitle: email ?? l10n.accountLocalHint,
                    onTap: () {
                      final signedIn = ref.read(authSessionProvider) != null;
                      context.push(signedIn ? '/account' : '/welcome');
                    },
                  ),
                  _LinkRow(
                    label: l10n.family,
                    onTap: () => context.push('/family'),
                  ),
                  _LinkRow(
                    label: l10n.babyProfile,
                    subtitle: profileSubtitle,
                    onTap: () => context.push('/baby'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                title: l10n.reminders,
                children: [
                  _SwitchRow(
                    label: l10n.feeding,
                    value: settings.feedingReminderEnabled,
                    onChanged: (enabled) {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .setFeedingReminderEnabled(enabled);
                      unawaited(_syncNotifications(ref));
                    },
                  ),
                  if (settings.feedingReminderEnabled)
                    _NotifyAfterStepper(
                      prefix: l10n.notifyAfter,
                      valueLabel: l10n.hoursValue('$hours'),
                      onMinus: hours <= 1
                          ? null
                          : () {
                              ref
                                  .read(reminderSettingsProvider.notifier)
                                  .setFeedingReminderHours(
                                    (hours - 1).toDouble(),
                                  );
                              unawaited(_syncNotifications(ref));
                            },
                      onPlus: hours >= 12
                          ? null
                          : () {
                              ref
                                  .read(reminderSettingsProvider.notifier)
                                  .setFeedingReminderHours(
                                    (hours + 1).toDouble(),
                                  );
                              unawaited(_syncNotifications(ref));
                            },
                    ),
                  _SwitchRow(
                    label: l10n.weight,
                    value: settings.weighReminderEnabled,
                    onChanged: (enabled) {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .setWeighReminderEnabled(enabled);
                      unawaited(_syncNotifications(ref));
                    },
                  ),
                  if (settings.weighReminderEnabled)
                    _NotifyAfterStepper(
                      prefix: l10n.notifyAfter,
                      valueLabel: l10n.daysValue('$days'),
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
                  _SwitchRow(
                    label: l10n.monthiversary,
                    value: settings.monthiversaryEnabled,
                    onChanged: (enabled) {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .setMonthiversaryEnabled(enabled);
                      unawaited(_syncNotifications(ref));
                    },
                  ),
                  _SwitchRow(
                    label: l10n.birthdayReminder,
                    value: settings.birthdayReminderEnabled,
                    onChanged: (enabled) {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .setBirthdayReminderEnabled(enabled);
                      unawaited(_syncNotifications(ref));
                    },
                  ),
                  _SwitchRow(
                    label: l10n.enableNotifications,
                    value: settings.notificationsEnabled,
                    onChanged: (enabled) {
                      unawaited(_setNotificationsEnabled(ref, enabled));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                title: l10n.settingsNight,
                children: [
                  _SwitchRow(
                    label: l10n.suppressNightFeedingReminders,
                    value: settings.suppressNightFeedingReminders,
                    onChanged: (enabled) {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .setSuppressNightFeedingReminders(enabled);
                      unawaited(_syncNotifications(ref));
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      l10n.quietHours,
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 0.15,
                        color: _muted(context),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: CompactSegmented<QuietHoursMode>(
                      segments: [
                        ButtonSegment(
                          value: QuietHoursMode.auto,
                          label: Text(l10n.quietHoursAuto),
                        ),
                        ButtonSegment(
                          value: QuietHoursMode.manual,
                          label: Text(l10n.quietHoursManual),
                        ),
                      ],
                      selected: settings.quietHoursMode,
                      onChanged: (mode) {
                        ref
                            .read(reminderSettingsProvider.notifier)
                            .setQuietHoursMode(mode);
                        unawaited(_syncNotifications(ref));
                      },
                    ),
                  ),
                  if (settings.quietHoursMode == QuietHoursMode.auto)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text(
                        l10n.currentSleepPattern(
                          NightQuietWindow.formatClock(
                            window.patternStartMinutes,
                          ),
                          NightQuietWindow.formatClock(
                            window.patternEndMinutes,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: 0.15,
                          color: _onSurface(context),
                        ),
                      ),
                    ),
                  if (settings.quietHoursMode == QuietHoursMode.manual) ...[
                    _TimeRow(
                      label: l10n.start,
                      minutes: settings.quietHoursStartMinutes,
                      onTap: () => unawaited(
                        _pickQuietTime(
                          context,
                          ref,
                          isStart: true,
                          minutes: settings.quietHoursStartMinutes,
                        ),
                      ),
                    ),
                    _TimeRow(
                      label: l10n.end,
                      minutes: settings.quietHoursEndMinutes,
                      onTap: () => unawaited(
                        _pickQuietTime(
                          context,
                          ref,
                          isStart: false,
                          minutes: settings.quietHoursEndMinutes,
                        ),
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(
                      l10n.notMedicalAdvice,
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 0.15,
                        color: _muted(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                title: l10n.settingsAbout,
                children: const [
                  Padding(
                    padding: EdgeInsets.fromLTRB(8, 4, 8, 8),
                    child: AppVersionFooter(textAlign: TextAlign.start),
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

Color _muted(BuildContext context) {
  return isDarkSurface(context)
      ? AppColors.muted
      : Theme.of(context).colorScheme.onSurfaceVariant;
}

Color _onSurface(BuildContext context) {
  return isDarkSurface(context)
      ? AppColors.onSurface
      : Theme.of(context).colorScheme.onSurface;
}

Future<void> _pickQuietTime(
  BuildContext context,
  WidgetRef ref, {
  required bool isStart,
  required int minutes,
}) async {
  final wrapped = NightQuietWindow.wrapMinutes(minutes);
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: wrapped ~/ 60, minute: wrapped % 60),
  );
  if (picked == null) return;
  final value = picked.hour * 60 + picked.minute;
  final notifier = ref.read(reminderSettingsProvider.notifier);
  if (isStart) {
    notifier.setQuietHoursStartMinutes(value);
  } else {
    notifier.setQuietHoursEndMinutes(value);
  }
  await _syncNotifications(ref);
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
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
              color: _muted(context),
            ),
          ),
        ),
        LumenSurface(radius: 18, child: Column(children: children)),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.onTap, this.subtitle});

  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 48,
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: _muted(context)),
            ),
      trailing: Icon(Icons.chevron_right, color: _muted(context)),
      onTap: onTap,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      minTileHeight: 48,
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _NotifyAfterStepper extends StatelessWidget {
  const _NotifyAfterStepper({
    required this.prefix,
    required this.valueLabel,
    required this.onMinus,
    required this.onPlus,
  });

  final String prefix;
  final String valueLabel;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              prefix,
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 0.15,
                color: _muted(context),
              ),
            ),
          ),
          CircleStepButton(icon: Icons.remove, onPressed: onMinus),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              valueLabel,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.15,
                color: _onSurface(context),
              ),
            ),
          ),
          CircleStepButton(icon: Icons.add, onPressed: onPlus),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minutes,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 48,
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, letterSpacing: 0.15),
      ),
      trailing: Text(
        NightQuietWindow.formatClock(minutes),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: _onSurface(context),
        ),
      ),
      onTap: onTap,
    );
  }
}
