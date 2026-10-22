import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/sleep_session.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/sleep_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/sleep_overlap.dart';

double sleepOverlapTapSize(WidgetRef ref) {
  return ref.read(themeSettingsProvider).nightMode ? 64 : 48;
}

/// Shows the block dialog. Editar o sono opens [sleep]. Never saves.
Future<void> showSleepBlockedDialog(
  BuildContext context, {
  required SleepSession sleep,
  required DateTime now,
  required double tapSize,
}) async {
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final clock = DateFormat.Hm(locale);
  final end = effectiveSleepEnd(sleep, now);
  final edit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        content: Text(
          l10n.sleepOverlapImpossible(
            clock.format(sleep.start.toLocal()),
            clock.format(end.toLocal()),
          ),
        ),
        actions: [
          SizedBox(
            height: tapSize,
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
          ),
          SizedBox(
            height: tapSize,
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.sleepOverlapEditSleep),
            ),
          ),
        ],
      );
    },
  );
  if (edit == true && context.mounted) {
    context.push('/sleep?id=${sleep.id}');
  }
}

/// True when [at] is outside this baby's sleep. An overlap is not saved.
Future<bool> allowEventOutsideSleep({
  required BuildContext context,
  required WidgetRef ref,
  required DateTime at,
  required String babyId,
}) async {
  final now = DateTime.now();
  final scopedId = babyId.isNotEmpty
      ? babyId
      : ref.read(activeBabyIdProvider);
  final sleep = sleepContaining(
    at,
    sleepsOfBaby(ref.read(sleepListProvider), scopedId),
    now,
  );
  if (sleep == null) return true;
  if (!context.mounted) return false;
  await showSleepBlockedDialog(
    context,
    sleep: sleep,
    now: now,
    tapSize: sleepOverlapTapSize(ref),
  );
  return false;
}
