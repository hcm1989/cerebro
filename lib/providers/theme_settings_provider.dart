import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/theme_settings.dart';
import '../services/hive_service.dart';
import 'hive_providers.dart';

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  Box<dynamic>? get _boxOrNull {
    if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
    return ref.read(settingsBoxProvider);
  }

  @override
  ThemeSettings build() {
    final box = _boxOrNull;
    if (box == null) {
      return const ThemeSettings(mode: ThemeMode.dark, nightMode: true);
    }
    final mode = _parseMode(box.get(HiveService.themeModeKey));
    return ThemeSettings(
      mode: mode,
      nightMode: mode == ThemeMode.dark,
    );
  }

  void setMode(ThemeMode mode) {
    final next = mode == ThemeMode.light ? ThemeMode.light : ThemeMode.dark;
    state = ThemeSettings(mode: next, nightMode: next == ThemeMode.dark);
    final box = _boxOrNull;
    box?.put(HiveService.themeModeKey, next.name);
    box?.put(HiveService.nightModeKey, next == ThemeMode.dark);
  }

  void setNightMode(bool nightMode) {
    setMode(nightMode ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleBrightness() {
    setMode(
      state.mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
  }

  ThemeMode _parseMode(dynamic raw) {
    if (raw == ThemeMode.light.name) return ThemeMode.light;
    return ThemeMode.dark;
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );
