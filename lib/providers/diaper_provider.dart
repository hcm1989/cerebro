import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/diaper.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class DiaperListNotifier extends Notifier<List<Diaper>> {
  Box<Diaper> get _box => ref.read(diaperBoxProvider);

  @override
  List<Diaper> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(Diaper diaper) {
    final id = diaper.id.isEmpty ? _uuid.v4() : diaper.id;
    final value = diaper.id == id ? diaper : diaper.copyWith(id: id);
    _box.put(id, value);
  }

  void update(Diaper diaper) {
    if (diaper.id.isEmpty || !_box.containsKey(diaper.id)) {
      return;
    }
    _box.put(diaper.id, diaper);
  }

  void remove(String id) {
    _box.delete(id);
  }

  List<Diaper> _sorted(Iterable<Diaper> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final diaperListProvider =
    NotifierProvider<DiaperListNotifier, List<Diaper>>(DiaperListNotifier.new);
