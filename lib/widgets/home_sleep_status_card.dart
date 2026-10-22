import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/sleep_session.dart';
import '../providers/clock_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/sleep_provider.dart';
import '../theme/app_colors.dart';
import '../utils/duration_format.dart';
import '../utils/night_quiet_window.dart';
import 'compact_ui.dart';

class HomeSleepStatusCard extends ConsumerWidget {
  const HomeSleepStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(appClockProvider);
    final sleeps = ref.watch(sleepListProvider);
    final window = ref.watch(nightQuietWindowProvider);
    final live = _inProgress(sleeps);
    final bedtime = _bedtimeHint(
      now: now,
      sleeps: sleeps,
      window: window,
    );
    if (live == null && bedtime == null) {
      return const SizedBox.shrink();
    }

    final dark = isDarkSurface(context);
    final accent = compactAccent(context);
    final message = live != null
        ? '${l10n.sleepingNow} · ${formatHoursMinutes(now.difference(live.start))}'
        : l10n.typicalBabyBedtime(bedtime!);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: compactBorder(context)),
            color: dark ? AppColors.surfaceAlt : AppColors.lightCard,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 8, live == null ? 12 : 4, 8),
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
                if (live != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor:
                          dark ? accent : AppColors.lightNavSelected,
                    ),
                    onPressed: () {
                      ref.read(sleepListProvider.notifier).update(
                        live.copyWith(end: DateTime.now()),
                      );
                    },
                    child: Text(l10n.wakeUp),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

SleepSession? _inProgress(Iterable<SleepSession> sleeps) {
  for (final session in sleeps) {
    if (session.end == null) return session;
  }
  return null;
}

/// Evening / typical-bedtime hint only when last night sleep has ended.
String? _bedtimeHint({
  required DateTime now,
  required Iterable<SleepSession> sleeps,
  required NightQuietWindow window,
}) {
  if (_inProgress(sleeps) != null) return null;
  SleepSession? lastNight;
  for (final session in sleeps) {
    if (session.end == null) continue;
    if (!NightQuietWindow.isNightSleep(session, now: now)) continue;
    if (lastNight == null || session.end!.isAfter(lastNight.end!)) {
      lastNight = session;
    }
  }
  if (lastNight == null) return null;
  if (!now.isAfter(lastNight.end!)) return null;
  if (!_inBedtimeWindow(now, window.patternStartMinutes)) return null;
  return NightQuietWindow.formatClock(window.patternStartMinutes);
}

bool _inBedtimeWindow(DateTime now, int typicalStartMinutes) {
  final local = now.toLocal();
  if (local.hour >= NightQuietWindow.lateStartHour) return true;
  final clock = local.hour * 60 + local.minute;
  final typical = NightQuietWindow.wrapMinutes(typicalStartMinutes);
  final until = NightQuietWindow.wrapMinutes(typical - clock);
  return until > 0 && until <= 2 * 60;
}
