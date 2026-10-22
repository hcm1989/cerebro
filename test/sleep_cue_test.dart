import 'dart:io';

import 'package:cerebro/models/sleep_cue.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/providers/sleep_cue_provider.dart';
import 'package:cerebro/services/hive_boxes.dart';
import 'package:cerebro/services/hive_service.dart';
import 'package:cerebro/utils/night_quiet_window.dart';
import 'package:cerebro/utils/sleep_cue_stats.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  test('SleepCue adapter typeId is 20', () {
    expect(SleepCueAdapter().typeId, 20);
  });

  test('typical cue time vs typical sleep start', () {
    final cues = [
      SleepCue(
        id: '1',
        dateTime: DateTime(2026, 3, 1, 0, 20),
        cues: const [SleepCueKind.yawn],
        followedBy: SleepCueFollowedBy.sleep,
      ),
      SleepCue(
        id: '2',
        dateTime: DateTime(2026, 3, 2, 0, 10),
        cues: const [SleepCueKind.eyeRub, SleepCueKind.yawn],
        followedBy: SleepCueFollowedBy.sleep,
      ),
      SleepCue(
        id: '3',
        dateTime: DateTime(2026, 3, 3, 0, 30),
        cues: const [SleepCueKind.stare],
        followedBy: SleepCueFollowedBy.sleep,
      ),
    ];
    final sleeps = [
      for (var i = 0; i < 5; i++)
        SleepSession(
          id: 's$i',
          start: DateTime(2026, 3, i + 1, 1),
          end: DateTime(2026, 3, i + 1, 7, 40),
        ),
    ];
    final window = NightQuietWindow.fromSleeps(sleeps);
    final comparison = cueVsSleepStart(cues: cues, window: window);
    expect(NightQuietWindow.formatClock(comparison.cueMinutes!), '00:20');
    expect(NightQuietWindow.formatClock(comparison.sleepStartMinutes), '01:00');
  });

  group('Hive CRUD', () {
    late Directory tempDir;
    late ProviderContainer container;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('cerebro_cues_');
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

    test('add persists multi-select cues', () {
      final notifier = container.read(sleepCueListProvider.notifier);
      notifier.add(
        SleepCue(
          id: 'cue-1',
          dateTime: DateTime(2026, 4, 1, 0, 15),
          cues: const [SleepCueKind.lateCry, SleepCueKind.yawn],
          followedBy: SleepCueFollowedBy.feeding,
          notes: 'short',
        ),
      );
      final stored = HiveBoxes.sleepCues.get('cue-1');
      expect(stored, isNotNull);
      expect(stored!.cues, [SleepCueKind.yawn, SleepCueKind.lateCry]);
      expect(stored.followedBy, SleepCueFollowedBy.feeding);
      expect(stored.notes, 'short');
      expect(container.read(sleepCueListProvider), hasLength(1));
    });
  });
}
