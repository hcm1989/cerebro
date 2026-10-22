import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/water_entry.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class WaterListNotifier extends Notifier<List<WaterEntry>> {
  Box<WaterEntry> get _box => ref.read(waterBoxProvider);

  @override
  List<WaterEntry> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(WaterEntry entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final value = entry.copyWith(id: id, babyId: stampBabyId(entry.babyId));
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.water,
      user: ref.read(authSessionProvider),
    );
  }

  void update(WaterEntry entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry);
    Attribution.touch(entry.id, SyncCollections.water);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.water);
  }

  List<WaterEntry> _sorted(Iterable<WaterEntry> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final waterListProvider =
    NotifierProvider<WaterListNotifier, List<WaterEntry>>(WaterListNotifier.new);
