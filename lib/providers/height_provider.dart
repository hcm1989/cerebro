import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/height_entry.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class HeightListNotifier extends Notifier<List<HeightEntry>> {
  Box<HeightEntry> get _box => ref.read(heightBoxProvider);

  @override
  List<HeightEntry> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(HeightEntry entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final value = entry.copyWith(
      id: id,
      date: startOfLocalDay(entry.date),
      babyId: stampBabyId(entry.babyId),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.height,
      user: ref.read(authSessionProvider),
    );
  }

  void update(HeightEntry entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry.copyWith(date: startOfLocalDay(entry.date)));
    Attribution.touch(entry.id, SyncCollections.height);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.height);
  }

  List<HeightEntry> _sorted(Iterable<HeightEntry> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.date.compareTo(a.date));
  }
}

final heightListProvider =
    NotifierProvider<HeightListNotifier, List<HeightEntry>>(
      HeightListNotifier.new,
    );
