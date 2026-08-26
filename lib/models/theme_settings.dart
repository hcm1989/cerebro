import 'package:flutter/material.dart';

class ThemeSettings {
  const ThemeSettings({
    required this.mode,
    required this.nightMode,
  });

  final ThemeMode mode;
  final bool nightMode;

  ThemeSettings copyWith({ThemeMode? mode, bool? nightMode}) {
    return ThemeSettings(
      mode: mode ?? this.mode,
      nightMode: nightMode ?? this.nightMode,
    );
  }
}
