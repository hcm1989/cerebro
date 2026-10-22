import '../models/sleep_cue.dart';
import 'night_quiet_window.dart';

/// Typical cue clock time vs typical night sleep start. Not medical advice.
class CueVsSleepStart {
  const CueVsSleepStart({
    required this.cueMinutes,
    required this.sleepStartMinutes,
  });

  final int? cueMinutes;
  final int sleepStartMinutes;

  bool get hasCue => cueMinutes != null;
}

CueVsSleepStart cueVsSleepStart({
  required Iterable<SleepCue> cues,
  required NightQuietWindow window,
}) {
  return CueVsSleepStart(
    cueMinutes: typicalCueMinutes(cues),
    sleepStartMinutes: window.patternStartMinutes,
  );
}

/// Median local clock time of cues. Prefers `followedBy == sleep` when ≥ 3.
int? typicalCueMinutes(Iterable<SleepCue> cues) {
  final all = cues.toList();
  if (all.isEmpty) return null;
  final followedSleep = [
    for (final cue in all)
      if (cue.followedBy == SleepCueFollowedBy.sleep) cue,
  ];
  final sample = followedSleep.length >= 3 ? followedSleep : all;
  return NightQuietWindow.circularMedianStarts([
    for (final cue in sample)
      NightQuietWindow.clockMinutes(cue.dateTime.toLocal()),
  ]);
}
