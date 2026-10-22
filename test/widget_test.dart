import 'dart:io';

import 'package:cerebro/app.dart';
import 'package:cerebro/l10n/app_localizations.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/widgets/baby_age_card.dart';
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
    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('Sono'), findsWidgets);
    expect(find.text('Água'), findsOneWidget);
  });

  testWidgets('Home 2x2 grid fits a 360px phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.localeTestValue = const Locale('pt', 'PT');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(const ProviderScope(child: CerebroApp()));
    await tester.pump();

    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('Sono'), findsWidgets);
    expect(find.text('Fralda'), findsOneWidget);
    expect(find.text('Peso'), findsOneWidget);
    expect(find.text('Água'), findsOneWidget);
    expect(find.text('Nota'), findsOneWidget);
    expect(find.text('Saúde'), findsOneWidget);
    expect(find.text('Sinais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('baby profile banner wraps as a paragraph on a 360px phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('pt', 'PT'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: BabyAgeCard(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    const hint =
        'Adicione a data de nascimento do bebé para mostrar a idade e melhorar as estimativas de alimentação e sono.';
    expect(find.text('Perfil do bebé'), findsOneWidget);
    expect(find.text(hint), findsOneWidget);
    expect(find.text('Adicionar perfil do bebé'), findsOneWidget);

    final paragraph = tester.getSize(find.text(hint));
    expect(paragraph.width, greaterThan(240));
    expect(paragraph.height, lessThan(140));
    expect(tester.takeException(), isNull);
  });
}
