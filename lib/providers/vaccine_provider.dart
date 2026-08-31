import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/vaccine.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class VaccineListNotifier extends Notifier<List<Vaccine>> {
  Box<Vaccine> get _box => ref.read(vaccineBoxProvider);

  @override
  List<Vaccine> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(Vaccine vaccine) {
    final id = vaccine.id.isEmpty ? _uuid.v4() : vaccine.id;
    final value = vaccine.copyWith(
      id: id,
      scheduledDate: startOfLocalDay(vaccine.scheduledDate),
    );
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.vaccine,
      user: ref.read(authSessionProvider),
    );
  }

  void update(Vaccine vaccine) {
    if (vaccine.id.isEmpty || !_box.containsKey(vaccine.id)) {
      return;
    }
    _box.put(
      vaccine.id,
      vaccine.copyWith(scheduledDate: startOfLocalDay(vaccine.scheduledDate)),
    );
    Attribution.touch(vaccine.id, SyncCollections.vaccine);
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.vaccine);
  }

  List<Vaccine> _sorted(Iterable<Vaccine> values) {
    return values.toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
  }
}

final vaccineListProvider =
    NotifierProvider<VaccineListNotifier, List<Vaccine>>(
      VaccineListNotifier.new,
    );
