import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/next_event_prediction.dart';
import '../utils/predictor.dart';
import 'feeding_provider.dart';
import 'sleep_provider.dart';

class Predictions {
  const Predictions({required this.feeding, required this.sleep});

  final NextEventPrediction feeding;
  final NextEventPrediction sleep;
}

final predictionProvider = Provider<Predictions>((ref) {
  final feedings = ref.watch(feedingListProvider);
  final sleeps = ref.watch(sleepListProvider);
  return Predictions(
    feeding: Predictor.nextFeeding(feedings),
    sleep: Predictor.nextSleep(sleeps),
  );
});
