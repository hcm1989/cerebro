import 'dart:io';

import 'package:cerebro/models/baby_profile.dart';
import 'package:cerebro/providers/baby_profile_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_');
    await HiveService.initForTest(tempDir.path);
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows can keep a handle open briefly after Hive.close.
    }
  });

  test('BabyProfile adapter typeId is 8', () {
    expect(BabyProfileAdapter().typeId, 8);
  });

  test('save and update baby profile in Hive', () {
    final notifier = container.read(babyProfileProvider.notifier);
    expect(container.read(babyProfileProvider), isNull);

    notifier.save(
      BabyProfile(
        id: '',
        name: 'Luna',
        birthDate: DateTime(2026, 6, 22),
        sex: BabySex.female,
        gestationalWeeks: 34,
      ),
    );

    final first = container.read(babyProfileProvider);
    expect(first, isNotNull);
    expect(first!.id, HiveService.currentBabyProfileKey);
    expect(first.name, 'Luna');
    expect(first.sex, BabySex.female);
    expect(first.gestationalWeeks, 34);
    expect(HiveBoxes.babyProfiles.length, 1);

    notifier.save(
      first.copyWith(
        name: 'Lua',
        dueDate: DateTime(2026, 8, 3),
        gestationalWeeks: null,
      ),
    );
    final updated = container.read(babyProfileProvider);
    expect(HiveBoxes.babyProfiles.length, 1);
    expect(updated, isNotNull);
    expect(updated!.name, 'Lua');
    expect(updated.dueDate!.toLocal().year, 2026);
    expect(updated.dueDate!.toLocal().month, 8);
    expect(updated.dueDate!.toLocal().day, 3);
    expect(updated.gestationalWeeks, isNull);
  });
}
