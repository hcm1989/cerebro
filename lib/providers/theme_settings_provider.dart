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
      return const ThemeSettings(mode: ThemeMode.system, nightMode: false);
    }
    return ThemeSettings(
      mode: _parseMode(box.get(HiveService.themeModeKey)),
      nightMode: box.get(HiveService.nightModeKey, defaultValue: false) == true,
    );
  }

  void setMode(ThemeMode mode) {
    state = state.copyWith(mode: mode);
    _boxOrNull?.put(HiveService.themeModeKey, mode.name);
  }

  void setNightMode(bool nightMode) {
    state = state.copyWith(nightMode: nightMode);
    _boxOrNull?.put(HiveService.nightModeKey, nightMode);
  }

  ThemeMode _parseMode(dynamic raw) {
    if (raw is String) {
      for (final mode in ThemeMode.values) {
        if (mode.name == raw) return mode;
      }
    }
    return ThemeMode.system;
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );
