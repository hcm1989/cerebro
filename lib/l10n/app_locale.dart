import 'package:flutter/widgets.dart';

enum AppLocale {
  en,
  ptPT;

  Locale toLocale() {
    return switch (this) {
      AppLocale.en => const Locale('en'),
      AppLocale.ptPT => const Locale('pt', 'PT'),
    };
  }

  String get code {
    return switch (this) {
      AppLocale.en => 'en',
      AppLocale.ptPT => 'pt_PT',
    };
  }

  static AppLocale parse(dynamic raw) {
    switch (raw) {
      case 'pt_PT':
      case 'pt':
        return AppLocale.ptPT;
      case 'en':
        return AppLocale.en;
      default:
        return fromPlatform();
    }
  }

  static AppLocale fromPlatform() {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    if (locale.languageCode == 'pt') return AppLocale.ptPT;
    return AppLocale.en;
  }
}
