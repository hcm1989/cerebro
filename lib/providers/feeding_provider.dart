import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/feeding.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class FeedingListNotifier extends Notifier<List<Feeding>> {
  Box<Feeding> get _box => ref.read(feedingBoxProvider);

  @override
  List<Feeding> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Feeding feeding) {
    final id = feeding.id.isEmpty ? _uuid.v4() : feeding.id;
    final value = feeding.copyWith(
      id: id,
      babyId: stampBabyId(feeding.babyId),
    );
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      id,
      SyncCollections.feeding,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Feeding feeding) {
    if (feeding.id.isEmpty || !_box.containsKey(feeding.id)) {
      return;
    }
    _box.put(feeding.id, feeding);
    Attribution.touch(feeding.id, SyncCollections.feeding);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.feeding);
  }

  List<Feeding> _sorted(Iterable<Feeding> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final feedingListProvider =
    NotifierProvider<FeedingListNotifier, List<Feeding>>(FeedingListNotifier.new);
