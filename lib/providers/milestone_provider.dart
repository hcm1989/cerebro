import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/milestone.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class MilestoneListNotifier extends Notifier<List<Milestone>> {
  Box<Milestone> get _box => ref.read(milestoneBoxProvider);

  @override
  List<Milestone> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(Milestone milestone) {
    final id = milestone.id.isEmpty ? _uuid.v4() : milestone.id;
    final value = milestone.id == id ? milestone : milestone.copyWith(id: id);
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

  List<Milestone> _sorted(Iterable<Milestone> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final milestoneListProvider =
    NotifierProvider<MilestoneListNotifier, List<Milestone>>(
      MilestoneListNotifier.new,
    );
