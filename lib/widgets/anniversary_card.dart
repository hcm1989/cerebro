import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/clock_provider.dart';
import '../providers/reminder_provider.dart';
import '../providers/reminder_settings_provider.dart';
import '../theme/app_colors.dart';
import '../utils/anniversary.dart';
import '../utils/baby_scope.dart';
import 'compact_ui.dart';

class AnniversaryCard extends ConsumerWidget {
  const AnniversaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(todayAnniversaryProvider);
    if (event == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final dark = isDarkSurface(context);
    final name = babyFirstName(event.babyName, l10n.baby);
    final message = event.kind == AnniversaryKind.birthday
        ? l10n.homeBirthday(event.ageCount)
        : l10n.homeMonthiversary(name, event.ageCount);
    final accent = compactAccent(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: compactTileDecoration(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 4, 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                      color: dark ? AppColors.onSurface : AppColors.lightText,
                    ),
                  ),
                ),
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
                    ref.read(reminderSettingsProvider.notifier).dismissAnniversary(
                      event.babyId,
                      ref.read(appClockProvider),
                    );
                  },
                  child: Text(l10n.dismiss),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
