import 'dart:io';

import 'package:cerebro/models/diaper.dart';
import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/water_entry.dart';
import 'package:cerebro/models/weight_entry.dart';
import 'package:cerebro/providers/diaper_provider.dart';
import 'package:cerebro/providers/feeding_provider.dart';
import 'package:cerebro/providers/sleep_provider.dart';
import 'package:cerebro/providers/water_provider.dart';
import 'package:cerebro/providers/weight_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/date_utils.dart';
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

  test('Feeding update keeps id and overwrites at', () {
    const id = 'feed-1';
    final originalAt = DateTime(2026, 3, 1, 8, 15);
    final updatedAt = DateTime(2026, 3, 1, 10, 45);
    final feeding = Feeding(
      id: id,
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 600,
      at: originalAt,
    );

    final notifier = container.read(feedingListProvider.notifier);
    notifier.add(feeding);
    notifier.update(feeding.copyWith(at: updatedAt));

    final box = HiveBoxes.feedings;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
  });

  test('Sleep update keeps one record and duration matches end-start', () {
    const id = 'sleep-1';
    final originalStart = DateTime(2026, 3, 1, 13);
    final originalEnd = DateTime(2026, 3, 1, 14);
    final updatedStart = DateTime(2026, 3, 1, 20, 10);
    final updatedEnd = DateTime(2026, 3, 1, 21, 40);

    final notifier = container.read(sleepListProvider.notifier);
    notifier.add(
      SleepSession(id: id, start: originalStart, end: originalEnd),
    );
    notifier.update(
      SleepSession(id: id, start: updatedStart, end: updatedEnd),
    );

    final box = HiveBoxes.sleeps;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.start, updatedStart);
    expect(stored.end, updatedEnd);
    expect(stored.duration, updatedEnd.difference(updatedStart));
  });

  test('Diaper update.at keeps id', () {
    const id = 'diaper-1';
    final originalAt = DateTime(2026, 3, 2, 9);
    final updatedAt = DateTime(2026, 3, 2, 11, 30);

    final notifier = container.read(diaperListProvider.notifier);
    notifier.add(Diaper(id: id, kind: DiaperKind.wet, at: originalAt));
    notifier.update(Diaper(id: id, kind: DiaperKind.both, at: updatedAt));

    final box = HiveBoxes.diapers;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.kind, DiaperKind.both);
  });

  test('Water update.at keeps id', () {
    const id = 'water-1';
    final originalAt = DateTime(2026, 3, 2, 7, 5);
    final updatedAt = DateTime(2026, 3, 2, 18, 20);

    final notifier = container.read(waterListProvider.notifier);
    notifier.add(WaterEntry(id: id, ml: 200, at: originalAt));
    notifier.update(WaterEntry(id: id, ml: 350, at: updatedAt));

    final box = HiveBoxes.waters;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.at, updatedAt);
    expect(stored.ml, 350);
  });

  test('Weight update.date is stored as local midnight with same id', () {
    const id = 'weight-1';
    final originalDate = DateTime(2026, 3, 3, 15, 40);
    final updatedDate = DateTime(2026, 3, 4, 22, 5);

    final notifier = container.read(weightListProvider.notifier);
    notifier.add(
      WeightEntry(
        id: id,
        kg: 4.2,
        subject: WeightSubject.baby,
        date: originalDate,
      ),
    );
    notifier.update(
      WeightEntry(
        id: id,
        kg: 4.35,
        subject: WeightSubject.baby,
        date: updatedDate,
      ),
    );

    final box = HiveBoxes.weights;
    expect(box.length, 1);
    final stored = box.get(id)!;
    expect(stored.id, id);
    expect(stored.date, startOfLocalDay(updatedDate));
    expect(stored.date.hour, 0);
    expect(stored.date.minute, 0);
    expect(stored.date.second, 0);
    expect(stored.kg, 4.35);
  });

  test('update with unknown id does not create a row', () {
    final at = DateTime(2026, 3, 5, 12);

    container.read(feedingListProvider.notifier).update(
      Feeding(
        id: 'missing-feed',
        kind: FeedingKind.bottle,
        side: BreastSide.none,
        durationSeconds: 120,
        at: at,
      ),
    );
    container.read(sleepListProvider.notifier).update(
      SleepSession(
        id: 'missing-sleep',
        start: at,
        end: at.add(const Duration(hours: 1)),
      ),
    );
    container.read(diaperListProvider.notifier).update(
      Diaper(id: 'missing-diaper', kind: DiaperKind.dirty, at: at),
    );
    container.read(waterListProvider.notifier).update(
      WaterEntry(id: 'missing-water', ml: 100, at: at),
    );
    container.read(weightListProvider.notifier).update(
      WeightEntry(
        id: 'missing-weight',
        kg: 3.9,
        subject: WeightSubject.mother,
        date: at,
      ),
    );

    expect(HiveBoxes.feedings.length, 0);
    expect(HiveBoxes.sleeps.length, 0);
    expect(HiveBoxes.diapers.length, 0);
    expect(HiveBoxes.waters.length, 0);
    expect(HiveBoxes.weights.length, 0);
  });

  test('update with empty id does not create a row', () {
    final at = DateTime(2026, 3, 5, 12);

    container.read(feedingListProvider.notifier).update(
      Feeding(
        id: '',
        kind: FeedingKind.breast,
        side: BreastSide.left,
        durationSeconds: 300,
        at: at,
      ),
    );
    container.read(sleepListProvider.notifier).update(
      SleepSession(id: '', start: at, end: at.add(const Duration(minutes: 40))),
    );
    container.read(diaperListProvider.notifier).update(
      Diaper(id: '', kind: DiaperKind.wet, at: at),
    );
    container.read(waterListProvider.notifier).update(
      WaterEntry(id: '', ml: 150, at: at),
    );
    container.read(weightListProvider.notifier).update(
      WeightEntry(id: '', kg: 62, subject: WeightSubject.mother, date: at),
    );

    expect(HiveBoxes.feedings.length, 0);
    expect(HiveBoxes.sleeps.length, 0);
    expect(HiveBoxes.diapers.length, 0);
    expect(HiveBoxes.waters.length, 0);
    expect(HiveBoxes.weights.length, 0);
  });

  test('Sleep update to in-progress closes other in-progress sessions', () {
    final startA = DateTime(2026, 3, 6, 8);
    final endA = DateTime(2026, 3, 6, 9);
    final startB = DateTime(2026, 3, 6, 10);

    final notifier = container.read(sleepListProvider.notifier);
    notifier.add(SleepSession(id: 'sleep-a', start: startA, end: endA));
    notifier.add(SleepSession(id: 'sleep-b', start: startB, end: null));

    expect(HiveBoxes.sleeps.length, 2);
    expect(HiveBoxes.sleeps.get('sleep-b')!.end, isNull);

    notifier.update(SleepSession(id: 'sleep-a', start: startA, end: null));

    expect(HiveBoxes.sleeps.length, 2);
    expect(HiveBoxes.sleeps.get('sleep-a')!.end, isNull);
    expect(HiveBoxes.sleeps.get('sleep-b')!.end, isNotNull);
  });

  test('copyWith can change persisted DateTime fields', () {
    final at = DateTime(2026, 3, 7, 9, 30);
    final later = DateTime(2026, 3, 8, 11, 45);
    expect(Feeding(
      id: 'f',
      kind: FeedingKind.breast,
      side: BreastSide.left,
      durationSeconds: 60,
      at: at,
    ).copyWith(at: later).at, later);
    expect(
      SleepSession(id: 's', start: at, end: later)
          .copyWith(start: later, end: null)
          .end,
      isNull,
    );
    expect(Diaper(id: 'd', kind: DiaperKind.wet, at: at).copyWith(at: later).at, later);
    expect(
      WeightEntry(id: 'w', kg: 4, subject: WeightSubject.baby, date: at)
          .copyWith(date: later)
          .date,
      later,
    );
    expect(WaterEntry(id: 'h', ml: 100, at: at).copyWith(at: later).at, later);
  });
}
