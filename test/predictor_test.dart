import 'package:cerebro/models/feeding.dart';
import 'package:cerebro/models/next_event_prediction.dart';
import 'package:cerebro/models/sleep_session.dart';
import 'package:cerebro/utils/predictor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Predictor.nextFeeding', () {
    test('empty is none', () {
      final now = DateTime(2026, 1, 1, 12);
      final prediction = Predictor.nextFeeding(const [], now: now);
      expect(prediction.confidence, PredictionConfidence.none);
      expect(prediction.sampleSize, 0);
      expect(prediction.estimatedAt, now);
    });

    test('three 2h intervals is high and next is last plus 2h', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 2))),
        _feeding('f3', t0.add(const Duration(hours: 4))),
        _feeding('f4', t0.add(const Duration(hours: 6))),
      ];
      final now = t0.add(const Duration(hours: 6, minutes: 30));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.confidence, PredictionConfidence.high);
      expect(prediction.sampleSize, 3);
      expect(prediction.typicalInterval, const Duration(hours: 2));
      expect(
        prediction.estimatedAt,
        t0.add(const Duration(hours: 8)),
      );
      expect(prediction.fromNow, const Duration(hours: 1, minutes: 30));
    });

    test('drops gaps longer than 8 hours', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 2))),
        _feeding('f3', t0.add(const Duration(hours: 4))),
        _feeding('f4', t0.add(const Duration(hours: 12, minutes: 1))),
      ];
      final last = feedings.last.at;
      final now = last.add(const Duration(minutes: 10));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.sampleSize, 2);
      expect(prediction.typicalInterval, const Duration(hours: 2));
      expect(prediction.estimatedAt, last.add(const Duration(hours: 2)));
      expect(prediction.confidence, PredictionConfidence.none);
    });

    test('high IQR is low confidence', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 1))),
        _feeding('f3', t0.add(const Duration(hours: 3))),
        _feeding('f4', t0.add(const Duration(hours: 11))),
      ];
      final last = feedings.last.at;
      final prediction = Predictor.nextFeeding(feedings, now: last);

      expect(prediction.sampleSize, 3);
      expect(prediction.typicalInterval, const Duration(hours: 2));
      expect(prediction.estimatedAt, last.add(const Duration(hours: 2)));
      expect(prediction.confidence, PredictionConfidence.low);
    });
  });

  group('Predictor.nextSleep', () {
    test('empty is none', () {
      final now = DateTime(2026, 1, 1, 12);
      final prediction = Predictor.nextSleep(const [], now: now);
      expect(prediction.confidence, PredictionConfidence.none);
      expect(prediction.sampleSize, 0);
      expect(prediction.estimatedAt, now);
    });

    test('three equal wake gaps is high and next is last end plus gap', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final sessions = [
        _sleep('s1', t0, const Duration(hours: 1)),
        _sleep('s2', t0.add(const Duration(hours: 3)), const Duration(hours: 1)),
        _sleep('s3', t0.add(const Duration(hours: 6)), const Duration(hours: 1)),
        _sleep('s4', t0.add(const Duration(hours: 9)), const Duration(hours: 1)),
      ];
      final now = t0.add(const Duration(hours: 10, minutes: 15));
      final prediction = Predictor.nextSleep(sessions, now: now);

      expect(prediction.confidence, PredictionConfidence.high);
      expect(prediction.sampleSize, 3);
      expect(prediction.typicalInterval, const Duration(hours: 2));
      expect(prediction.estimatedAt, t0.add(const Duration(hours: 12)));
    });

    test('clock fallback rolls a past typical start to tomorrow', () {
      final sessions = [
        _sleep('s1', DateTime(2026, 1, 1, 21), const Duration(hours: 1)),
        _sleep('s2', DateTime(2026, 1, 2, 21), const Duration(hours: 1)),
        _sleep('s3', DateTime(2026, 1, 3, 21), const Duration(hours: 1)),
      ];
      final now = DateTime(2026, 1, 3, 22);
      final prediction = Predictor.nextSleep(sessions, now: now);

      expect(prediction.confidence, isNot(PredictionConfidence.none));
      expect(prediction.estimatedAt, DateTime(2026, 1, 4, 21));
    });
  });
}

Feeding _feeding(String id, DateTime at) {
  return Feeding(
    id: id,
    kind: FeedingKind.breast,
    side: BreastSide.left,
    durationSeconds: 600,
    at: at,
  );
}

SleepSession _sleep(String id, DateTime start, Duration duration) {
  return SleepSession(id: id, start: start, end: start.add(duration));
}
