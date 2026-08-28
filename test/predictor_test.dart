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

    test('past estimate stays past and nextCycleAt is first future cycle', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final last = t0.add(const Duration(hours: 6));
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 2))),
        _feeding('f3', t0.add(const Duration(hours: 4))),
        _feeding('f4', last),
      ];
      final interval = const Duration(hours: 2);
      final now = last.add(const Duration(hours: 2, minutes: 30));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.estimatedAt, last.add(interval));
      expect(prediction.fromNow!.isNegative, isTrue);
      expect(prediction.fromNow, const Duration(minutes: -30));
      expect(prediction.nextCycleAt, last.add(const Duration(hours: 4)));
      expect(prediction.nextCycleAt!.isAfter(now), isTrue);
    });

    test('future estimate is last plus interval', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final last = t0.add(const Duration(hours: 6));
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 2))),
        _feeding('f3', t0.add(const Duration(hours: 4))),
        _feeding('f4', last),
      ];
      final interval = const Duration(hours: 2);
      final now = last.add(const Duration(minutes: 30));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.estimatedAt, last.add(interval));
      expect(prediction.fromNow!.isNegative, isFalse);
      expect(prediction.fromNow, const Duration(hours: 1, minutes: 30));
      expect(prediction.nextCycleAt, isNull);
    });

    test('utc last feeding estimates in local clock', () {
      final localLast = DateTime(2026, 3, 15, 10, 30);
      final interval = const Duration(hours: 2);
      final lastUtc = localLast.toUtc();
      final feedings = [
        _feeding('f1', lastUtc.subtract(interval)),
        _feeding('f2', lastUtc),
      ];
      final now = localLast.add(const Duration(minutes: 10));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.estimatedAt, isNotNull);
      expect(prediction.estimatedAt!.isUtc, isFalse);
      expect(prediction.estimatedAt, localLast.add(interval));
    });

    test('all gaps over 8h fall back to average of those gaps', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 9))),
        _feeding('f3', t0.add(const Duration(hours: 20))),
        _feeding('f4', t0.add(const Duration(hours: 30))),
      ];
      final last = feedings.last.at;
      final now = last.add(const Duration(minutes: 15));
      final prediction = Predictor.nextFeeding(feedings, now: now);

      expect(prediction.sampleSize, 3);
      expect(prediction.typicalInterval, const Duration(hours: 10));
      expect(prediction.estimatedAt, last.add(const Duration(hours: 10)));
      expect(prediction.fromNow, const Duration(hours: 9, minutes: 45));
    });

    test('one feeding plus age-band uses the band interval', () {
      final last = DateTime(2026, 1, 1, 10);
      final band = const Duration(hours: 3);
      final now = last.add(const Duration(minutes: 20));
      final prediction = Predictor.nextFeeding(
        [_feeding('f1', last)],
        now: now,
        ageBandInterval: band,
      );

      expect(prediction.usedAgeBand, isTrue);
      expect(prediction.typicalInterval, band);
      expect(prediction.estimatedAt, last.add(band));
      expect(prediction.fromNow!.isNegative, isFalse);
      expect(prediction.ageBandInterval, band);
      expect(prediction.babyInterval, isNull);
    });

    test('few samples lean on age-band, many lean on this baby', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final few = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 2))),
        _feeding('f3', t0.add(const Duration(hours: 4))),
      ];
      final band = const Duration(hours: 4);
      final fewPrediction = Predictor.nextFeeding(
        few,
        now: t0.add(const Duration(hours: 4, minutes: 10)),
        ageBandInterval: band,
      );
      expect(fewPrediction.sampleSize, 2);
      expect(fewPrediction.babyInterval, const Duration(hours: 2));
      expect(
        fewPrediction.typicalInterval,
        Predictor.blendIntervals(
          babyInterval: const Duration(hours: 2),
          ageBandInterval: band,
          sampleSize: 2,
        ),
      );

      final many = [
        for (var i = 0; i < 7; i++)
          _feeding('m$i', t0.add(Duration(hours: i * 2))),
      ];
      final manyPrediction = Predictor.nextFeeding(
        many,
        now: t0.add(const Duration(hours: 12, minutes: 10)),
        ageBandInterval: band,
      );
      expect(manyPrediction.sampleSize, 6);
      expect(manyPrediction.babyInterval, const Duration(hours: 2));
      final babyWeight = Predictor.babyBlendWeight(6);
      expect(babyWeight, 0.85);
      expect(
        manyPrediction.typicalInterval.inMinutes,
        lessThan(fewPrediction.typicalInterval.inMinutes),
      );
    });

    test('blended past estimate is overdue not rolled forward', () {
      final last = DateTime(2026, 1, 1, 10);
      final band = const Duration(hours: 2);
      final now = last.add(const Duration(hours: 3));
      final prediction = Predictor.nextFeeding(
        [_feeding('f1', last)],
        now: now,
        ageBandInterval: band,
      );
      expect(prediction.estimatedAt, last.add(band));
      expect(prediction.fromNow!.isNegative, isTrue);
      expect(prediction.nextCycleAt, last.add(const Duration(hours: 4)));
    });

    test('exactly 8h feeding gap is kept', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final feedings = [
        _feeding('f1', t0),
        _feeding('f2', t0.add(const Duration(hours: 3))),
        _feeding('f3', t0.add(const Duration(hours: 6))),
        _feeding('f4', t0.add(const Duration(hours: 14))),
      ];
      final last = feedings.last.at;
      final prediction = Predictor.nextFeeding(feedings, now: last);

      expect(prediction.sampleSize, 3);
      expect(prediction.typicalInterval, const Duration(hours: 3));
      expect(prediction.estimatedAt, last.add(const Duration(hours: 3)));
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

    test('past sleep estimate stays past and nextCycleAt is first future cycle', () {
      final t0 = DateTime(2026, 1, 1, 8);
      final sessions = [
        _sleep('s1', t0, const Duration(hours: 1)),
        _sleep('s2', t0.add(const Duration(hours: 3)), const Duration(hours: 1)),
        _sleep('s3', t0.add(const Duration(hours: 6)), const Duration(hours: 1)),
        _sleep('s4', t0.add(const Duration(hours: 9)), const Duration(hours: 1)),
      ];
      final lastEnd = t0.add(const Duration(hours: 10));
      final now = lastEnd.add(const Duration(hours: 2, minutes: 30));
      final prediction = Predictor.nextSleep(sessions, now: now);

      expect(prediction.typicalInterval, const Duration(hours: 2));
      expect(prediction.estimatedAt, lastEnd.add(const Duration(hours: 2)));
      expect(prediction.fromNow!.isNegative, isTrue);
      expect(prediction.fromNow, const Duration(minutes: -30));
      expect(prediction.nextCycleAt, lastEnd.add(const Duration(hours: 4)));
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
