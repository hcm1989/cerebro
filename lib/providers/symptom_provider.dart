import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/symptom.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class SymptomListNotifier extends Notifier<List<Symptom>> {
  Box<Symptom> get _box => ref.read(symptomBoxProvider);

  @override
  List<Symptom> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Symptom symptom) {
    final id = symptom.id.isEmpty ? _uuid.v4() : symptom.id;
    final value = symptom.copyWith(
      id: id,
      babyId: stampBabyId(symptom.babyId),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.symptom,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Symptom symptom) {
    if (symptom.id.isEmpty || !_box.containsKey(symptom.id)) {
      return;
    }
    _box.put(symptom.id, symptom);
    Attribution.touch(symptom.id, SyncCollections.symptom);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.symptom);
  }

  List<Symptom> _sorted(Iterable<Symptom> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final symptomListProvider =
    NotifierProvider<SymptomListNotifier, List<Symptom>>(
      SymptomListNotifier.new,
    );
