import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/clock_provider.dart';
import '../theme/app_colors.dart';
import '../utils/age_format.dart';
import '../utils/anniversary.dart';
import '../utils/baby_age.dart';
import '../utils/baby_scope.dart';
import '../widgets/baby_avatar.dart';
import '../widgets/compact_ui.dart';

class BabyListScreen extends ConsumerWidget {
  const BabyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final babies = ref.watch(babyListProvider);
    final activeId = ref.watch(activeBabyIdProvider);
    final now = ref.watch(appClockProvider);
    final muted = isDarkSurface(context)
        ? AppColors.muted
        : AppColors.lightMuted;

    return CompactPageScaffold(
      title: l10n.profile,
      children: [
        if (babies.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 12),
            child: Text(
              l10n.addBabyProfile,
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 0.15,
                color: muted,
              ),
            ),
          )
        else
          for (final baby in babies)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/baby/edit?id=${baby.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    decoration: compactTileDecoration(context),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 56),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                        child: Row(
                          children: [
                            BabyAvatar(
                              name: baby.name,
                              photoPath: baby.photoPath,
                              radius: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    babyFirstName(baby.name, l10n.baby),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.15,
                                    ),
                                  ),
                                  Text(
                                    formatChronologicalAge(
                                      l10n,
                                      BabyAge.compute(baby, now: now),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      letterSpacing: 0.15,
                                      color: muted,
                                    ),
                                  ),
                                  Text(
                                    l10n.nextMonthiversary(
                                      formatDayMonth(
                                        nextMonthiversaryDate(
                                          baby.birthDate,
                                          now,
                                        ),
                                      ),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      letterSpacing: 0.15,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (baby.id == activeId)
                              Icon(
                                Icons.check,
                                color: compactAccent(context),
                              ),
                            Icon(Icons.chevron_right, color: muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: () => context.push('/baby/edit?new=1'),
            child: Text(
              l10n.addBaby,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
