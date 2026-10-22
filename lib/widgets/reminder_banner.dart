import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/reminder.dart';
import '../providers/reminder_settings_provider.dart';
import '../theme/app_colors.dart';
import 'compact_ui.dart';

class ReminderBanner extends ConsumerWidget {
  const ReminderBanner({super.key, required this.reminder});

  final AppReminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    final message = _message(l10n, reminder);
    final accent = compactAccent(context);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: compactBorder(context)),
          color: dark ? AppColors.surfaceAlt : AppColors.lightCard,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.15,
                  color: dark ? AppColors.accent : AppColors.lightText,
                ),
              ),
              Row(
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: dark
                          ? accent
                          : AppColors.lightNavSelected,
                    ),
                    onPressed: () => _dismiss(ref),
                    child: Text(l10n.dismiss),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: dark
                          ? accent
                          : AppColors.lightNavSelected,
                    ),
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
