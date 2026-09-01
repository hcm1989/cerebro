import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/mother_walk.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

double motherWalkKmOnLocalDay(List<MotherWalk> walks, DateTime day) {
  final localDay = startOfLocalDay(day.toLocal());
  var total = 0.0;
  for (final walk in walks) {
    if (isSameLocalDay(walk.startedAt, localDay)) {
      total += walk.distanceKm;
    }
  }
  return total;
}

List<MotherWalk> motherWalksOnLocalDay(List<MotherWalk> walks, DateTime day) {
  final localDay = startOfLocalDay(day.toLocal());
  return [
    for (final walk in walks)
      if (isSameLocalDay(walk.startedAt, localDay)) walk,
  ];
}

class MotherWalkListNotifier extends Notifier<List<MotherWalk>> {
  Box<MotherWalk> get _box => ref.read(motherWalkBoxProvider);

  @override
  List<MotherWalk> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(MotherWalk walk) {
    final id = walk.id.isEmpty ? _uuid.v4() : walk.id;
    final value = walk.id == id ? walk : walk.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.motherWalk,
      user: ref.read(authSessionProvider),
    );
  }

  void update(MotherWalk walk) {
    if (walk.id.isEmpty || !_box.containsKey(walk.id)) {
      return;
    }
    _box.put(walk.id, walk);
    Attribution.touch(walk.id, SyncCollections.motherWalk);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.motherWalk);
  }

  List<MotherWalk> _sorted(Iterable<MotherWalk> values) {
    return values.toList()..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }
}

final motherWalkListProvider =
    NotifierProvider<MotherWalkListNotifier, List<MotherWalk>>(
      MotherWalkListNotifier.new,
    );
