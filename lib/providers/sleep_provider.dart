import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/reminder_settings.dart';
import '../models/sleep_session.dart';
import '../services/attribution.dart';
import '../services/hive_boxes.dart';
import '../services/hive_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/night_quiet_window.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class SleepListNotifier extends Notifier<List<SleepSession>> {
  Box<SleepSession> get _box => ref.read(sleepBoxProvider);

  @override
  List<SleepSession> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(SleepSession session) {
    final stamped = session.copyWith(babyId: stampBabyId(session.babyId));
    if (stamped.end == null) {
      _closeOtherInProgress(stamped.id, stamped.babyId);
    }
    final id = stamped.id.isEmpty ? _uuid.v4() : stamped.id;
    final value = stamped.id == id ? stamped : stamped.copyWith(id: id);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.sleep,
      user: ref.read(authSessionProvider),
    );
    _recomputeQuietWindow();
  }

  void update(SleepSession session) {
    if (session.id.isEmpty || !_box.containsKey(session.id)) {
      return;
    }
    if (session.end == null) {
      _closeOtherInProgress(session.id, session.babyId);
    }
    _box.put(session.id, session);
    Attribution.touch(session.id, SyncCollections.sleep);
    _recomputeQuietWindow();
  }

  void _closeOtherInProgress(String keepId, String babyId) {
    final now = DateTime.now();
    final active = babyId.isNotEmpty ? babyId : readActiveBabyId();
    for (final existing in _box.values.toList()) {
      if (existing.end == null &&
          existing.id != keepId &&
          matchesActiveBaby(existing.babyId, active)) {
        _box.put(existing.id, existing.copyWith(end: now));
        Attribution.touch(existing.id, SyncCollections.sleep);
      }
    }
  }

  void remove(String id) {
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.sleep);
    _recomputeQuietWindow();
  }

  void _recomputeQuietWindow() {
    final active = readActiveBabyId();
    final window = NightQuietWindow.fromSleeps(
      forActiveBaby(_box.values, (e) => e.babyId, active),
    );
    try {
      if (!Hive.isBoxOpen(HiveService.settingsBox)) return;
      final box = HiveBoxes.settings;
      box.put(
        HiveService.learnedNightStartMinutesKey,
        window.patternStartMinutes,
      );
      box.put(
        HiveService.learnedNightEndMinutesKey,
        window.patternEndMinutes,
      );
      final mode = box.get(HiveService.quietHoursModeKey);
      if (mode != QuietHoursMode.manual.name && mode != 'manual') {
        box.put(HiveService.quietHoursStartMinutesKey, window.startMinutes);
        box.put(HiveService.quietHoursEndMinutesKey, window.endMinutes);
        box.put(
          HiveService.quietHoursStartKey,
          window.startMinutes ~/ 60,
        );
        box.put(HiveService.quietHoursEndKey, window.endMinutes ~/ 60);
      }
    } catch (_) {}
  }

  List<SleepSession> _sorted(Iterable<SleepSession> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.start.compareTo(a.start));
  }
}

final sleepListProvider =
    NotifierProvider<SleepListNotifier, List<SleepSession>>(
      SleepListNotifier.new,
    );
