import 'dart:io';

import 'package:cerebro/models/height_entry.dart';
import 'package:cerebro/providers/height_provider.dart';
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

  test('HeightEntry adapter typeId is 12', () {
    expect(HeightEntryAdapter().typeId, 12);
  });

  test('initForTest opens heights box', () {
    expect(Hive.isBoxOpen(HiveService.heightsBox), isTrue);
  });

  test('add stores local midnight and keeps id', () {
    const id = 'height-1';
    final notifier = container.read(heightListProvider.notifier);
    notifier.add(
      HeightEntry(
        id: id,
        cm: 67.6,
        date: DateTime(2026, 4, 1, 15, 30),
      ),
    );

    expect(HiveBoxes.heights.length, 1);
    final stored = HiveBoxes.heights.get(id)!;
    expect(stored.id, id);
    expect(stored.cm, 67.6);
    expect(stored.date, DateTime(2026, 4, 1));
    expect(stored.date.hour, 0);
    expect(stored.date.minute, 0);
  });

  test('add mints id when empty', () {
    final notifier = container.read(heightListProvider.notifier);
    notifier.add(
      HeightEntry(id: '', cm: 50, date: DateTime(2026, 4, 2, 8)),
    );

    expect(HiveBoxes.heights.length, 1);
    final stored = HiveBoxes.heights.values.single;
    expect(stored.id, isNotEmpty);
    expect(stored.cm, 50);
    expect(stored.date, DateTime(2026, 4, 2));
  });

  test('update keeps id and overwrites cm and date', () {
    const id = 'height-2';
    final notifier = container.read(heightListProvider.notifier);
    notifier.add(
      HeightEntry(id: id, cm: 50, date: DateTime(2026, 4, 1, 9)),
    );
    notifier.update(
      HeightEntry(id: id, cm: 51.5, date: DateTime(2026, 4, 8, 18)),
    );

    expect(HiveBoxes.heights.length, 1);
    final stored = HiveBoxes.heights.get(id)!;
    expect(stored.id, id);
    expect(stored.cm, 51.5);
    expect(stored.date, DateTime(2026, 4, 8));
  });

  test('update with unknown id does not create a row', () {
    container.read(heightListProvider.notifier).update(
      HeightEntry(id: 'missing', cm: 60, date: DateTime(2026, 4, 3)),
    );
    expect(HiveBoxes.heights.length, 0);
  });

  test('update with empty id does not create a row', () {
    container.read(heightListProvider.notifier).update(
      HeightEntry(id: '', cm: 60, date: DateTime(2026, 4, 3)),
    );
    expect(HiveBoxes.heights.length, 0);
  });

  test('remove deletes the hive row', () {
    const id = 'height-del';
    final notifier = container.read(heightListProvider.notifier);
    notifier.add(
      HeightEntry(id: id, cm: 64, date: DateTime(2026, 4, 4)),
    );
    expect(HiveBoxes.heights.length, 1);
    notifier.remove(id);
    expect(HiveBoxes.heights.length, 0);
    expect(HiveBoxes.heights.get(id), isNull);
  });

  test('list is newest date first', () async {
    final notifier = container.read(heightListProvider.notifier);
    notifier.add(
      HeightEntry(id: 'older', cm: 50, date: DateTime(2026, 3, 1)),
    );
    notifier.add(
      HeightEntry(id: 'newer', cm: 55, date: DateTime(2026, 4, 1)),
    );

    await Future<void>.delayed(Duration.zero);
    final list = container.read(heightListProvider);
    expect(list.map((e) => e.id).toList(), ['newer', 'older']);
  });
}
