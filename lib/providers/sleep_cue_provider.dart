import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'package:uuid/uuid.dart';

import '../models/sleep_cue.dart';
import '../services/hive_service.dart';
import '../utils/baby_scope.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class SleepCueListNotifier extends Notifier<List<SleepCue>> {
  Box<SleepCue> get _box => ref.read(sleepCueBoxProvider);

  @override
  List<SleepCue> build() {
    if (!Hive.isBoxOpen(HiveService.sleepCuesBox)) return const [];
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(SleepCue cue) {
    final id = cue.id.isEmpty ? _uuid.v4() : cue.id;
    final value = cue.copyWith(
      id: id,
      cues: SleepCue.normalizeCues(cue.cues),
      babyId: stampBabyId(cue.babyId),
    );
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
  }

  void update(SleepCue cue) {
    if (cue.id.isEmpty || !_box.containsKey(cue.id)) return;
    _box.put(cue.id, cue.copyWith(cues: SleepCue.normalizeCues(cue.cues)));
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
  }

  void remove(String id) {
    _box.delete(id);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
  }

  List<SleepCue> _sorted(Iterable<SleepCue> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }
}

final sleepCueListProvider =
    NotifierProvider<SleepCueListNotifier, List<SleepCue>>(
      SleepCueListNotifier.new,
    );
