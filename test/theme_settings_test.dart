import 'dart:io';

import 'package:cerebro/providers/theme_settings_provider.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_theme_');
    await HiveService.initForTest(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('themeMode defaults to dark and persists in the Hive settings box', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);
    expect(
      Hive.box(HiveService.settingsBox).get(HiveService.themeModeKey),
      isNull,
    );

    container.read(themeSettingsProvider.notifier).toggleBrightness();
    expect(container.read(themeSettingsProvider).mode, ThemeMode.light);
    expect(
      Hive.box(HiveService.settingsBox).get(HiveService.themeModeKey),
      'light',
    );

    container.read(themeSettingsProvider.notifier).toggleBrightness();
    expect(container.read(themeSettingsProvider).mode, ThemeMode.dark);
    expect(
      Hive.box(HiveService.settingsBox).get(HiveService.themeModeKey),
      'dark',
    );
  });

  test('themeMode is restored from Hive on a new container', () async {
    await Hive.box(HiveService.settingsBox).put(HiveService.themeModeKey, 'light');

    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(themeSettingsProvider).mode, ThemeMode.light);
  });
}
