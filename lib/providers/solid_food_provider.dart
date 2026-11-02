import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/solid_food.dart';
import '../services/attribution.dart';
import '../services/hive_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class SolidFoodListNotifier extends Notifier<List<SolidFood>> {
  Box<SolidFood> get _box => ref.read(solidFoodBoxProvider);

  @override
  List<SolidFood> build() {
    if (!_boxReady()) return const [];
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(SolidFood food) {
    final id = food.id.isEmpty ? _uuid.v4() : food.id;
    final value = food.copyWith(
      id: id,
      food: food.food.trim(),
      babyId: stampBabyId(food.babyId),
    );
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      id,
      SyncCollections.solidFood,
      user: ref.read(authSessionProvider),
    );
  }

  void update(SolidFood food) {
    if (food.id.isEmpty || !_box.containsKey(food.id)) return;
    _box.put(food.id, food.copyWith(food: food.food.trim()));
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(food.id, SyncCollections.solidFood);
  }

  void remove(String id) {
    _box.delete(id);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.markDeleted(id, SyncCollections.solidFood);
  }

  List<SolidFood> _sorted(Iterable<SolidFood> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

bool _boxReady() {
  try {
    return Hive.isBoxOpen(HiveService.solidFoodsBox);
  } catch (_) {
    return false;
  }
}

final solidFoodListProvider =
    NotifierProvider<SolidFoodListNotifier, List<SolidFood>>(
      SolidFoodListNotifier.new,
    );
