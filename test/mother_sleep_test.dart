import 'dart:io';

import 'package:cerebro/models/mother_sleep.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/models/timeline_entry.dart';
import 'package:cerebro/providers/mother_sleep_provider.dart';
import 'package:cerebro/providers/sleep_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/day_entries.dart';
import 'package:cerebro/utils/stats_calculator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cerebro_msleep_');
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

  test('MotherSleep typeId is 16; baby SleepSession stays 1', () {
    expect(MotherSleepAdapter().typeId, 16);
    expect(SleepSessionAdapter().typeId, 1);
  });

  test('start mother sleep is in progress; second start closes the first', () {
    final notifier = container.read(motherSleepListProvider.notifier);
    notifier.startNow();
    notifier.startNow();

    final stored = HiveBoxes.motherSleeps.values.toList();
    expect(stored, hasLength(2));
    final open = stored.where((s) => s.endAt == null);
    expect(open, hasLength(1));
    expect(inProgressMotherSleep(stored), isNotNull);
  });

  test('wake saves duration and history is mother not baby', () {
    final start = DateTime(2026, 8, 30, 22, 15);
    final end = start.add(const Duration(hours: 7, minutes: 20));
    final notifier = container.read(motherSleepListProvider.notifier);
    notifier.add(MotherSleep(id: 'm1', startAt: start));
    notifier.wake(
      HiveBoxes.motherSleeps.get('m1')!,
      at: end,
    );

    final stored = HiveBoxes.motherSleeps.get('m1')!;
    expect(stored.endAt, end);
    expect(stored.duration, const Duration(hours: 7, minutes: 20));
    expect(HiveBoxes.sleeps.isEmpty, isTrue);

    final entries = timelineForLocalDay(
      start,
      sleeps: HiveBoxes.sleeps.values,
      motherSleeps: HiveBoxes.motherSleeps.values,
    );
    expect(entries.whereType<SleepTimelineEntry>(), isEmpty);
    expect(entries.whereType<MotherSleepTimelineEntry>(), hasLength(1));
  });

  test('end before start crosses midnight', () {
    final start = DateTime(2026, 8, 30, 23);
    final pickedEnd = DateTime(2026, 8, 30, 7);
    expect(
      resolveMotherSleepEnd(start, pickedEnd),
      DateTime(2026, 8, 31, 7),
    );
    final session = MotherSleep(
      id: 'night',
      startAt: start,
      endAt: pickedEnd,
    );
    expect(session.duration, const Duration(hours: 8));

    container.read(motherSleepListProvider.notifier).add(session);
    final stored = HiveBoxes.motherSleeps.get('night')!;
    expect(stored.endAt, DateTime(2026, 8, 31, 7));
    expect(stored.duration, const Duration(hours: 8));
  });

  test('baby sleep stats ignore mother sleep', () {
    final day = DateTime(2026, 8, 30, 8);
    container.read(sleepListProvider.notifier).add(
      SleepSession(
        id: 'baby',
        start: day,
        end: day.add(const Duration(hours: 2)),
      ),
    );
    container.read(motherSleepListProvider.notifier).add(
      MotherSleep(
        id: 'mom',
        startAt: day.add(const Duration(hours: 1)),
        endAt: day.add(const Duration(hours: 9)),
      ),
    );

    final snapshot = snapshotForLocalDay(
      day: day,
      feedings: const [],
      sleeps: HiveBoxes.sleeps.values,
      diapers: const [],
      waters: const [],
    );
    expect(snapshot.sleepTotal, const Duration(hours: 2));
    expect(snapshot.sleeps, hasLength(1));
    expect(snapshot.sleeps.first.id, 'baby');

    final babyHours = StatsCalculator.sleepHoursByDay(
      HiveBoxes.sleeps.values.toList(),
      days: 1,
      now: day,
    );
    expect(babyHours.single.value, closeTo(2, 0.0001));

    final motherHours = StatsCalculator.motherSleepHoursByDay(
      HiveBoxes.motherSleeps.values.toList(),
      days: 1,
      now: day,
    );
    expect(motherHours.single.value, closeTo(8, 0.0001));
    expect(
      motherSleepTotalOnLocalDay(HiveBoxes.motherSleeps.values, day),
      const Duration(hours: 8),
    );
  });

  test('last night vs today split on start day', () {
    final now = DateTime(2026, 8, 31, 10);
    final lastNightStart = DateTime(2026, 8, 30, 23);
    final napStart = DateTime(2026, 8, 31, 14);
    final notifier = container.read(motherSleepListProvider.notifier);
    notifier.add(
      MotherSleep(
        id: 'night',
        startAt: lastNightStart,
        endAt: DateTime(2026, 8, 31, 7),
      ),
    );
    notifier.add(
      MotherSleep(
        id: 'nap',
        startAt: napStart,
        endAt: napStart.add(const Duration(hours: 1)),
      ),
    );

    final sessions = HiveBoxes.motherSleeps.values;
    expect(motherSleepLastNight(sessions, now), const Duration(hours: 8));
    expect(motherSleepToday(sessions, now), const Duration(hours: 1));
  });

  test('typical bedtime needs three starts', () {
    expect(typicalMotherBedtime(const []), isNull);
    final sessions = [
      MotherSleep(
        id: 'a',
        startAt: DateTime(2026, 8, 28, 22, 30),
        endAt: DateTime(2026, 8, 29, 6),
      ),
      MotherSleep(
        id: 'b',
        startAt: DateTime(2026, 8, 29, 22, 0),
        endAt: DateTime(2026, 8, 30, 6),
      ),
      MotherSleep(
        id: 'c',
        startAt: DateTime(2026, 8, 30, 23, 0),
        endAt: DateTime(2026, 8, 31, 7),
      ),
    ];
    final typical = typicalMotherBedtime(sessions, now: DateTime(2026, 8, 31));
    expect(typical, isNotNull);
    expect(typical!.hour, 22);
  });

  test('update unknown id does not create a row', () {
    final notifier = container.read(motherSleepListProvider.notifier);
    notifier.update(
      MotherSleep(
        id: 'missing',
        startAt: DateTime(2026, 8, 30, 22),
        endAt: DateTime(2026, 8, 31, 6),
      ),
    );
    expect(HiveBoxes.motherSleeps.isEmpty, isTrue);
  });
}
