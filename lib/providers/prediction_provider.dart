import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/next_event_prediction.dart';
import '../utils/age_bands.dart';
import '../utils/predictor.dart';
import 'baby_profile_provider.dart';
import 'clock_provider.dart';
import 'feeding_provider.dart';
import 'sleep_provider.dart';

class Predictions {
  const Predictions({required this.feeding, required this.sleep});

  final NextEventPrediction feeding;
  final NextEventPrediction sleep;
}

final predictionProvider = Provider<Predictions>((ref) {
  final now = ref.watch(appClockProvider);
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  final age = ref.watch(babyAgeProvider);
  final band = age == null ? null : AgeBands.forDays(age.bandDays);
  return Predictions(
    feeding: Predictor.nextFeeding(
      feedings,
      now: now,
      ageBandInterval: band?.feedingInterval,
    ),
    sleep: Predictor.nextSleep(
      sleeps,
      now: now,
      ageBandWakeInterval: band?.wakeInterval,
      ageBandDailySleep: band?.dailySleep,
    ),
  );
});
