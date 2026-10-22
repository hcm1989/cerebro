import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/milestone.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class MilestoneListNotifier extends Notifier<List<Milestone>> {
  Box<Milestone> get _box => ref.read(milestoneBoxProvider);

  @override
  List<Milestone> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Milestone milestone) {
    final id = milestone.id.isEmpty ? _uuid.v4() : milestone.id;
    final value = milestone.copyWith(
      id: id,
      babyId: stampBabyId(milestone.babyId),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.milestone,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Milestone milestone) {
    if (milestone.id.isEmpty || !_box.containsKey(milestone.id)) {
      return;
    }
    _box.put(milestone.id, milestone);
    Attribution.touch(milestone.id, SyncCollections.milestone);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.milestone);
  }

  List<Milestone> _sorted(Iterable<Milestone> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final milestoneListProvider =
    NotifierProvider<MilestoneListNotifier, List<Milestone>>(
      MilestoneListNotifier.new,
    );
