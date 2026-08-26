import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/sleep_session.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class SleepListNotifier extends Notifier<List<SleepSession>> {
  Box<SleepSession> get _box => ref.read(sleepBoxProvider);

  @override
  List<SleepSession> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void add(SleepSession session) {
    if (session.end == null) {
      _closeOtherInProgress(session.id);
    }
    final id = session.id.isEmpty ? _uuid.v4() : session.id;
    final value = session.id == id ? session : session.copyWith(id: id);
    _box.put(id, value);
  }

  void update(SleepSession session) {
    if (session.id.isEmpty || !_box.containsKey(session.id)) {
      return;
    }
    if (session.end == null) {
      _closeOtherInProgress(session.id);
    }
    _box.put(session.id, session);
  }

  void _closeOtherInProgress(String keepId) {
    final now = DateTime.now();
    for (final existing in _box.values.toList()) {
      if (existing.end == null && existing.id != keepId) {
        _box.put(existing.id, existing.copyWith(end: now));
      }
    }
  }

  void remove(String id) {
    _box.delete(id);
  }

  List<SleepSession> _sorted(Iterable<SleepSession> values) {
    return values.toList()..sort((a, b) => b.start.compareTo(a.start));
  }
}

final sleepListProvider =
    NotifierProvider<SleepListNotifier, List<SleepSession>>(
      SleepListNotifier.new,
    );
