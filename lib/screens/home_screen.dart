import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../providers/daily_summary_provider.dart';
import '../providers/theme_settings_provider.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/language_button.dart';
import '../widgets/large_action_button.dart';
import '../widgets/prediction_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(dailySummaryProvider);
    final settings = ref.watch(themeSettingsProvider);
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
            Text(l10n.appTitle),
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
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          DailySummaryCard(summary: summary),
          const SizedBox(height: 16),
          const PredictionCard(),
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
          SizedBox(
            width: double.infinity,
            height: secondaryHeight,
            child: night
                ? FilledButton(
                    onPressed: () => context.push('/notes/new'),
                    child: Text(l10n.addNote),
                  )
                : OutlinedButton(
                    onPressed: () => context.push('/notes/new'),
                    child: Text(l10n.addNote),
                  ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: secondaryHeight,
            child: OutlinedButton(
              onPressed: () => context.go('/history'),
              child: Text(l10n.todaysHistory),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: secondaryHeight,
            child: OutlinedButton(
              onPressed: () => context.go('/stats'),
              child: Text(l10n.statistics),
            ),
          ),
        ],
      ),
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
