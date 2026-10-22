import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/diaper.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class DiaperListNotifier extends Notifier<List<Diaper>> {
  Box<Diaper> get _box => ref.read(diaperBoxProvider);

  @override
  List<Diaper> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Diaper diaper) {
    final id = diaper.id.isEmpty ? _uuid.v4() : diaper.id;
    final value = diaper.copyWith(
      id: id,
      babyId: stampBabyId(diaper.babyId),
    );
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      id,
      SyncCollections.diaper,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Diaper diaper) {
    if (diaper.id.isEmpty || !_box.containsKey(diaper.id)) {
      return;
    }
    _box.put(diaper.id, diaper);
    Attribution.touch(diaper.id, SyncCollections.diaper);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.diaper);
  }

  List<Diaper> _sorted(Iterable<Diaper> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final diaperListProvider =
    NotifierProvider<DiaperListNotifier, List<Diaper>>(DiaperListNotifier.new);
