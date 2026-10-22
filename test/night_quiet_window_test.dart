import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/utils/night_quiet_window.dart';
import 'package:flutter_test/flutter_test.dart';

SleepSession _night({
  required String id,
  required DateTime start,
  DateTime? end,
}) {
  return SleepSession(id: id, start: start, end: end);
}

void main() {
  group('NightQuietWindow.fromSleeps', () {
    test('falls back to 00:30–08:00 with fewer than 5 nights', () {
      final sleeps = [
        for (var i = 0; i < 4; i++)
          _night(
            id: 'n$i',
            start: DateTime(2026, 3, i + 1, 1),
            end: DateTime(2026, 3, i + 1, 7, 40),
          ),
      ];
      final window = NightQuietWindow.fromSleeps(sleeps);
      expect(window.fromData, isFalse);
      expect(window.startMinutes, 30);
      expect(window.endMinutes, 8 * 60);
      expect(window.patternLabel, '00:30–08:00');
    });

    test('learns ~01:00–07:40 and quiet start minus 30 minutes', () {
      final sleeps = [
        _night(
          id: '1',
          start: DateTime(2026, 3, 1, 1),
          end: DateTime(2026, 3, 1, 7),
        ),
        _night(
          id: '2',
          start: DateTime(2026, 3, 2, 1, 10),
          end: DateTime(2026, 3, 2, 7, 30),
        ),
        _night(
          id: '3',
          start: DateTime(2026, 3, 3, 0, 50),
          end: DateTime(2026, 3, 3, 8),
        ),
        _night(
          id: '4',
          start: DateTime(2026, 3, 4, 1),
          end: DateTime(2026, 3, 4, 7, 40),
        ),
        _night(
          id: '5',
          start: DateTime(2026, 3, 5, 1, 20),
          end: DateTime(2026, 3, 5, 7, 50),
        ),
      ];
      final window = NightQuietWindow.fromSleeps(sleeps);
      expect(window.fromData, isTrue);
      expect(NightQuietWindow.formatClock(window.patternStartMinutes), '01:00');
      expect(NightQuietWindow.formatClock(window.patternEndMinutes), '07:40');
      expect(NightQuietWindow.formatClock(window.startMinutes), '00:30');
      expect(window.patternLabel, '01:00–07:40');
    });

    test('counts late starts (hour >= 20) even if shorter than 4h', () {
      final sleeps = [
        for (var i = 0; i < 5; i++)
          _night(
            id: 'l$i',
            start: DateTime(2026, 4, i + 1, 21, 15),
            end: DateTime(2026, 4, i + 1, 23),
          ),
      ];
      final window = NightQuietWindow.fromSleeps(sleeps);
      expect(window.fromData, isTrue);
      expect(window.patternStartMinutes, 21 * 60 + 15);
      expect(window.startMinutes, 20 * 60 + 45);
    });

    test('skips null end for median wake time', () {
      final sleeps = [
        _night(
          id: '1',
          start: DateTime(2026, 3, 1, 1),
          end: DateTime(2026, 3, 1, 7, 40),
        ),
        _night(
          id: '2',
          start: DateTime(2026, 3, 2, 1),
          end: DateTime(2026, 3, 2, 7, 40),
        ),
        _night(
          id: '3',
          start: DateTime(2026, 3, 3, 1),
          end: DateTime(2026, 3, 3, 7, 40),
        ),
        _night(
          id: '4',
          start: DateTime(2026, 3, 4, 1),
          end: DateTime(2026, 3, 4, 7, 40),
        ),
        _night(id: '5', start: DateTime(2026, 3, 5, 1)),
      ];
      final window = NightQuietWindow.fromSleeps(
        sleeps,
        now: DateTime(2026, 3, 5, 6),
      );
      expect(window.fromData, isTrue);
      expect(window.patternEndMinutes, 7 * 60 + 40);
    });
  });

  group('NightQuietWindow.contains', () {
    const window = NightQuietWindow(
      startMinutes: 30,
      endMinutes: 8 * 60,
      patternStartMinutes: 60,
      patternEndMinutes: 7 * 60 + 40,
      fromData: true,
    );

    test('wraps midnight: 00:30 inclusive, 08:00 exclusive', () {
      expect(window.contains(DateTime(2026, 1, 1, 0, 29)), isFalse);
      expect(window.contains(DateTime(2026, 1, 1, 0, 30)), isTrue);
      expect(window.contains(DateTime(2026, 1, 1, 2)), isTrue);
      expect(window.contains(DateTime(2026, 1, 1, 7, 59)), isTrue);
      expect(window.contains(DateTime(2026, 1, 1, 8)), isFalse);
      expect(window.contains(DateTime(2026, 1, 1, 23)), isFalse);
    });

    test('postpones a due time inside 00:30–08:00 to 08:00', () {
      expect(
        NightQuietWindow.postponeToWindowEnd(
          DateTime(2026, 1, 1, 1),
          startMinutes: 30,
          endMinutes: 8 * 60,
        ),
        DateTime(2026, 1, 1, 8),
      );
      expect(
        NightQuietWindow.postponeToWindowEnd(
          DateTime(2026, 1, 1, 15),
          startMinutes: 30,
          endMinutes: 8 * 60,
        ),
        DateTime(2026, 1, 1, 15),
      );
    });

    test('daytime nap is not night quiet', () {
      final now = DateTime(2026, 1, 1, 17, 1);
      expect(
        window.isNightQuiet(
          now: now,
          sleeps: [_night(id: 'nap', start: now.subtract(const Duration(hours: 1)))],
        ),
        isFalse,
      );
      expect(
        window.isNightQuiet(
          now: now,
          sleeps: [_night(id: 'zero', start: now)],
        ),
        isFalse,
      );
    });

    test('in-progress sleep started after 20:00 is night quiet', () {
      final now = DateTime(2026, 1, 1, 22);
      expect(
        window.isNightQuiet(
          now: now,
          sleeps: [_night(id: 'night', start: DateTime(2026, 1, 1, 20, 30))],
        ),
        isTrue,
      );
    });

    test('in-progress daytime sleep is not quiet even outside the window', () {
      final now = DateTime(2026, 1, 1, 15);
      expect(
        window.suppressesFeeding(
          now: now,
          sleeps: [_night(id: 'live', start: now.subtract(const Duration(hours: 1)))],
        ),
        isFalse,
      );
      expect(window.suppressesFeeding(now: now, sleeps: const []), isFalse);
    });
  });
}
