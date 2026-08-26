import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../l10n/app_locale.dart';
import '../services/hive_service.dart';
import 'hive_providers.dart';

class LocaleSettingsNotifier extends Notifier<AppLocale> {
  Box<dynamic>? get _boxOrNull {
    if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
    return ref.read(settingsBoxProvider);
  }

  @override
  AppLocale build() {
    final box = _boxOrNull;
    if (box == null) return AppLocale.fromPlatform();
    return AppLocale.parse(box.get(HiveService.localeKey));
  }

  void setLocale(AppLocale locale) {
    state = locale;
    _boxOrNull?.put(HiveService.localeKey, locale.code);
  }
}

final localeSettingsProvider =
    NotifierProvider<LocaleSettingsNotifier, AppLocale>(
      LocaleSettingsNotifier.new,
    );
