import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/height_entry.dart';
import '../utils/date_utils.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class HeightListNotifier extends Notifier<List<HeightEntry>> {
  Box<HeightEntry> get _box => ref.read(heightBoxProvider);

  @override
  List<HeightEntry> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(HeightEntry entry) {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final value = entry.copyWith(id: id, date: startOfLocalDay(entry.date));
    _box.put(id, value);
  }

  void update(HeightEntry entry) {
    if (entry.id.isEmpty || !_box.containsKey(entry.id)) {
      return;
    }
    _box.put(entry.id, entry.copyWith(date: startOfLocalDay(entry.date)));
  }

  void remove(String id) {
    _box.delete(id);
  }

  List<HeightEntry> _sorted(Iterable<HeightEntry> values) {
    return values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}

final heightListProvider =
    NotifierProvider<HeightListNotifier, List<HeightEntry>>(
      HeightListNotifier.new,
    );
