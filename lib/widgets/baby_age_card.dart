import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/baby_profile_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../utils/age_format.dart';

class BabyAgeCard extends ConsumerWidget {
  const BabyAgeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(babyProfileProvider);
    final age = ref.watch(babyAgeProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final tapSize = night ? 64.0 : 48.0;

    if (profile == null || age == null) {
      return _OnboardingBanner(tapSize: tapSize);
    }

    final l10n = AppLocalizations.of(context);
    final name = profile.name.trim();
    final chrono = formatChronologicalAge(l10n, age);
    final corrected = formatCorrectedAge(l10n, age);
    final ageLine = corrected == null
        ? '${l10n.ageLabel}: $chrono'
        : '${l10n.ageLabel}: $chrono · ${l10n.correctedAgeLabel}: $corrected';

    return Card(
      child: InkWell(
        onTap: () => context.push('/baby'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.child_care, size: 28, color: _iconColor(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? l10n.babyProfile : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ageLine,
                      softWrap: true,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 18,
                        height: 1.35,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit,
                size: 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingBanner extends StatelessWidget {
  const _OnboardingBanner({required this.tapSize});

  final double tapSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final overlayRight = viewPadding.right > 24 ? 72.0 : 0.0;
    final overlayBottom = viewPadding.bottom > 24 ? 72.0 : 0.0;

    return Padding(
      padding: EdgeInsets.only(right: overlayRight, bottom: overlayBottom),
      child: Card(
        color: theme.colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 280;
              final titleStyle = theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              );
              final title = Text(
                l10n.babyProfile,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (stacked) ...[
                    Icon(
                      Icons.child_care,
                      size: 28,
                      color: _iconColor(context),
                    ),
                    const SizedBox(height: 8),
                    title,
                  ] else
                    Row(
                      children: [
                        Icon(
                          Icons.child_care,
                          size: 28,
                          color: _iconColor(context),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: title),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.onboardingBabyHint,
                    softWrap: true,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16,
                      height: 1.4,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: math.max(tapSize, 48),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: Size(double.infinity, math.max(tapSize, 48)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () => context.push('/baby'),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.addBabyProfile,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

Color _iconColor(BuildContext context) {
  return Theme.of(context).colorScheme.onSurface;
}
