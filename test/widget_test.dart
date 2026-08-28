import 'dart:io';

import 'package:cerebro/app.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_');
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

  testWidgets('Cerebro home shows title and Feeding in English', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: CerebroApp()));
    await tester.pump();
    expect(find.text('Cerebro'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Feeding'), 80);
    expect(find.text('Feeding'), findsOneWidget);
  });

  testWidgets('Cerebro home shows Portuguese (Portugal) labels', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: CerebroApp()));
    await tester.pump();
    expect(find.text('Cerebro'), findsWidgets);
    expect(find.text('Ainda não há registos hoje'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Alimentação'), 80);
    expect(find.text('Alimentação'), findsOneWidget);
  });
}
