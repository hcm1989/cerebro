import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/sleep_session.dart';
import '../services/attribution.dart';
import '../services/remote_mappers.dart';
import 'auth_provider.dart';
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
    Attribution.touch(
      id,
      SyncCollections.sleep,
      user: ref.read(authSessionProvider),
    );
  }

  void update(SleepSession session) {
    if (session.id.isEmpty || !_box.containsKey(session.id)) {
      return;
    }
    if (session.end == null) {
      _closeOtherInProgress(session.id);
    }
    _box.put(session.id, session);
    Attribution.touch(session.id, SyncCollections.sleep);
  }

  void _closeOtherInProgress(String keepId) {
    final now = DateTime.now();
    for (final existing in _box.values.toList()) {
      if (existing.end == null && existing.id != keepId) {
        _box.put(existing.id, existing.copyWith(end: now));
        Attribution.touch(existing.id, SyncCollections.sleep);
      }
    }
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.sleep);
  }

  List<SleepSession> _sorted(Iterable<SleepSession> values) {
    return values.toList()..sort((a, b) => b.start.compareTo(a.start));
  }
}

final sleepListProvider =
    NotifierProvider<SleepListNotifier, List<SleepSession>>(
      SleepListNotifier.new,
    );
