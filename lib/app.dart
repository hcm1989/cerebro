import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'providers/locale_settings_provider.dart';
import 'providers/theme_settings_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/night_theme.dart';
import 'widgets/notification_tap_binder.dart';

class CerebroApp extends ConsumerWidget {
  const CerebroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(themeSettingsProvider);
    final locale = ref.watch(localeSettingsProvider).toLocale();
    final router = ref.watch(appRouterProvider);
    final dark = settings.mode != ThemeMode.light;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light,
      darkTheme: NightTheme.data,
      themeMode: settings.mode == ThemeMode.light
          ? ThemeMode.light
          : ThemeMode.dark,
      themeAnimationDuration: Duration.zero,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return NotificationTapBinder(
          router: router,
          child: MediaQuery(
            data: media.copyWith(
              disableAnimations: dark || media.disableAnimations,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
