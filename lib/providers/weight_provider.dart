import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/weight_entry.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class WeightListNotifier extends Notifier<List<WeightEntry>> {
  Box<WeightEntry> get _box => ref.read(weightBoxProvider);

  @override
  List<WeightEntry> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(WeightEntry entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final babyId = entry.subject == WeightSubject.baby
        ? stampBabyId(entry.babyId)
        : entry.babyId;
    final value = entry.copyWith(
      id: id,
      date: startOfLocalDay(entry.date),
      babyId: babyId,
    );
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      id,
      SyncCollections.weight,
      user: ref.read(authSessionProvider),
    );
  }

  void update(WeightEntry entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry.copyWith(date: startOfLocalDay(entry.date)));
    Attribution.touch(entry.id, SyncCollections.weight);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.weight);
  }

  List<WeightEntry> _sorted(Iterable<WeightEntry> values, String activeId) {
    final filtered = [
      for (final value in values)
        if (value.subject == WeightSubject.mother ||
            matchesActiveBaby(value.babyId, activeId))
          value,
    ];
    return filtered..sort((a, b) => b.date.compareTo(a.date));
  }
}

final weightListProvider =
    NotifierProvider<WeightListNotifier, List<WeightEntry>>(
      WeightListNotifier.new,
    );
