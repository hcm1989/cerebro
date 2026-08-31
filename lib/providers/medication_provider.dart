import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/medication.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class MedicationListNotifier extends Notifier<List<Medication>> {
  Box<Medication> get _box => ref.read(medicationBoxProvider);

  @override
  List<Medication> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(Medication medication) {
    final id = medication.id.isEmpty ? _uuid.v4() : medication.id;
    final value = medication.id == id
        ? medication
        : medication.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.medication,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Medication medication) {
    if (medication.id.isEmpty || !_box.containsKey(medication.id)) {
      return;
    }
    _box.put(medication.id, medication);
    Attribution.touch(medication.id, SyncCollections.medication);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.medication);
  }

  List<Medication> _sorted(Iterable<Medication> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final medicationListProvider =
    NotifierProvider<MedicationListNotifier, List<Medication>>(
      MedicationListNotifier.new,
    );
