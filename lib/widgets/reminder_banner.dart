import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder.dart';
import '../providers/reminder_settings_provider.dart';
import '../providers/theme_settings_provider.dart';

class ReminderBanner extends ConsumerWidget {
  const ReminderBanner({super.key, required this.reminder});

  final AppReminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final message = _message(l10n, reminder);

    return Card(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: night ? 64 : 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: const TextStyle(fontSize: 18, height: 1.3),
              ),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _dismiss(ref),
                    child: Text(l10n.dismiss),
                  ),
                  TextButton(
                    onPressed: () {
                      ref
                          .read(reminderSettingsProvider.notifier)
                          .snoozeThirtyMinutes();
                    },
                    child: Text(l10n.snoozeThirtyMin),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _dismiss(WidgetRef ref) {
    final notifier = ref.read(reminderSettingsProvider.notifier);
    switch (reminder.kind) {
      case ReminderKind.feedingDue:
        notifier.dismissFeeding();
      case ReminderKind.weighBaby:
        notifier.dismissWeigh();
      case ReminderKind.medicationDue:
        final id = reminder.relatedId;
        final at = reminder.at;
        if (id != null && at != null) {
          notifier.dismissMedication(id, at);
        }
      case ReminderKind.vaccineDue:
      case ReminderKind.appointmentDue:
        break;
    }
  }
}

String _message(AppLocalizations l10n, AppReminder reminder) {
  switch (reminder.kind) {
    case ReminderKind.feedingDue:
      return l10n.hoursSinceLastFeeding(reminder.hoursLabel ?? '');
    case ReminderKind.weighBaby:
      return l10n.timeToWeighBaby;
    case ReminderKind.medicationDue:
      final name = reminder.message;
      if (name == null || name.isEmpty) return l10n.medicationDue;
      return '${l10n.medicationDue}: $name';
    case ReminderKind.vaccineDue:
      return reminder.message ?? '';
    case ReminderKind.appointmentDue:
      return reminder.message ?? '';
  }
}
