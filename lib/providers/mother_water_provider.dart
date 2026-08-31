import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/mother_water.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

int motherWaterMlOnLocalDay(List<MotherWater> waters, DateTime day) {
  final localDay = startOfLocalDay(day.toLocal());
  var total = 0;
  for (final entry in waters) {
    if (isSameLocalDay(entry.at, localDay)) {
      total += entry.ml;
    }
  }
  return total;
}

List<MotherWater> motherWatersOnLocalDay(
  List<MotherWater> waters,
  DateTime day,
) {
  final localDay = startOfLocalDay(day.toLocal());
  return [
    for (final entry in waters)
      if (isSameLocalDay(entry.at, localDay)) entry,
  ];
}

class MotherWaterListNotifier extends Notifier<List<MotherWater>> {
  Box<MotherWater> get _box => ref.read(motherWaterBoxProvider);

  @override
  List<MotherWater> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(MotherWater entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final value = entry.id == id ? entry : entry.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.motherWater,
      user: ref.read(authSessionProvider),
    );
  }

  void update(MotherWater entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry);
    Attribution.touch(entry.id, SyncCollections.motherWater);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.motherWater);
  }

  List<MotherWater> _sorted(Iterable<MotherWater> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final motherWaterListProvider =
    NotifierProvider<MotherWaterListNotifier, List<MotherWater>>(
      MotherWaterListNotifier.new,
    );
