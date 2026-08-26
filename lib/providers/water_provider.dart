import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/water_entry.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class WaterListNotifier extends Notifier<List<WaterEntry>> {
  Box<WaterEntry> get _box => ref.read(waterBoxProvider);

  @override
  List<WaterEntry> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(WaterEntry entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final value = entry.id == id ? entry : entry.copyWith(id: id);
    _box.put(id, value);
  }

  void update(WaterEntry entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry);
  }

  void remove(String id) {
    _box.delete(id);
  }

  List<WaterEntry> _sorted(Iterable<WaterEntry> values) {
    return values.toList()..sort((a, b) => b.at.compareTo(a.at));
  }
}

final waterListProvider =
    NotifierProvider<WaterListNotifier, List<WaterEntry>>(WaterListNotifier.new);
