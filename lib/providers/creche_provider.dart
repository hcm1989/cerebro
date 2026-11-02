import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/care_origin.dart';
import '../models/creche_intake.dart';
import '../models/creche_stock.dart';
import '../services/attribution.dart';
import '../services/hive_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

CareOrigin? careOriginFor(Iterable<CareOrigin> origins, String recordId) {
  if (recordId.isEmpty) return null;
  for (final origin in origins) {
    if (origin.recordId == recordId) return origin;
  }
  return null;
}

class CareOriginListNotifier extends Notifier<List<CareOrigin>> {
  Box<CareOrigin> get _box => ref.read(careOriginBoxProvider);

  @override
  List<CareOrigin> build() {
    if (!_open(HiveService.careOriginsBox)) return const [];
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  CareOrigin? byRecord(String recordId) => careOriginFor(state, recordId);

  void upsert({
    String? id,
    required String recordId,
    CrecheMood? mood,
    String activity = '',
    String babyId = '',
  }) {
    if (recordId.isEmpty || !_open(HiveService.careOriginsBox)) return;
    final existing = byRecord(recordId);
    final originId = (id != null && id.isNotEmpty)
        ? id
        : (existing?.id.isNotEmpty == true ? existing!.id : _uuid.v4());
    final value = CareOrigin(
      id: originId,
      recordId: recordId,
      mood: mood,
      activity: activity.trim(),
      babyId: stampBabyId(babyId.isNotEmpty ? babyId : (existing?.babyId ?? '')),
    );
    _box.put(originId, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      originId,
      SyncCollections.careOrigin,
      user: existing == null ? ref.read(authSessionProvider) : null,
    );
  }

  void remove(CareOrigin origin) {
    if (!_open(HiveService.careOriginsBox)) return;
    _box.delete(origin.id);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.markDeleted(origin.id, SyncCollections.careOrigin);
  }

  void restore(CareOrigin origin) {
    if (origin.id.isEmpty || !_open(HiveService.careOriginsBox)) return;
    _box.put(origin.id, origin);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(origin.id, SyncCollections.careOrigin);
  }

  List<CareOrigin> _sorted(Iterable<CareOrigin> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered;
  }
}

class CrecheIntakeListNotifier extends Notifier<List<CrecheIntake>> {
  Box<CrecheIntake> get _box => ref.read(crecheIntakeBoxProvider);

  @override
  List<CrecheIntake> build() {
    if (!_open(HiveService.crecheIntakesBox)) return const [];
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void save(CrecheIntake intake) {
    if (!_open(HiveService.crecheIntakesBox)) return;
    final babyId = stampBabyId(intake.babyId);
    final day = startOfLocalDay(intake.day);
    final id = crecheIntakeId(babyId, day);
    final existing = _box.get(id);
    final value = intake.copyWith(id: id, babyId: babyId, day: day);
    _box.put(id, value);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(
      id,
      SyncCollections.crecheIntake,
      user: existing == null ? ref.read(authSessionProvider) : null,
    );
  }

  void remove(String id) {
    if (id.isEmpty || !_open(HiveService.crecheIntakesBox)) return;
    _box.delete(id);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.markDeleted(id, SyncCollections.crecheIntake);
  }

  void restore(CrecheIntake intake) {
    if (intake.id.isEmpty || !_open(HiveService.crecheIntakesBox)) return;
    _box.put(intake.id, intake);
    state = _sorted(_box.values, ref.read(activeBabyIdProvider));
    Attribution.touch(intake.id, SyncCollections.crecheIntake);
  }

  List<CrecheIntake> _sorted(Iterable<CrecheIntake> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.day.compareTo(a.day));
  }
}

class CrecheStockNotifier extends Notifier<CrecheStock> {
  Box<CrecheStock> get _box => ref.read(crecheStockBoxProvider);

  @override
  CrecheStock build() {
    final activeId = ref.watch(activeBabyIdProvider);
    if (!_open(HiveService.crecheStockBox)) {
      return CrecheStock(id: crecheStockKey(activeId), babyId: activeId);
    }
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _read(activeId);
    });
    ref.onDispose(sub.cancel);
    return _read(activeId);
  }

  /// One diaper and [wipes]. Returns true when either count lands on 0.
  bool consumeChange({required int wipes}) {
    final current = state;
    final used = wipes < 0 ? 0 : wipes;
    final nextDiapers = current.diapers > 0 ? current.diapers - 1 : 0;
    final nextWipes = current.wipes > used ? current.wipes - used : 0;
    _write(
      current.copyWith(diapers: nextDiapers, wipes: nextWipes),
    );
    return nextDiapers == 0 || nextWipes == 0;
  }

  /// Wipes-only edit. Returns true when wipes land on 0.
  bool adjustWipes(int delta) {
    if (delta == 0) return false;
    final next = state.wipes + delta;
    final clamped = next < 0 ? 0 : next;
    _write(state.copyWith(wipes: clamped));
    return clamped == 0;
  }

  void restoreChange({required int wipes}) {
    final used = wipes < 0 ? 0 : wipes;
    _write(
      state.copyWith(
        diapers: state.diapers + 1,
        wipes: state.wipes + used,
      ),
    );
  }

  void setDiapers(int value) =>
      _write(state.copyWith(diapers: value < 0 ? 0 : value));

  void setWipes(int value) =>
      _write(state.copyWith(wipes: value < 0 ? 0 : value));

  void setMilk(int value) => _write(state.copyWith(milk: value < 0 ? 0 : value));

  void setMilkUnit(CrecheMilkUnit unit) => _write(state.copyWith(milkUnit: unit));

  void addDiapers(int amount) {
    if (amount <= 0) return;
    setDiapers(state.diapers + amount);
  }

  void addWipes(int amount) {
    if (amount <= 0) return;
    setWipes(state.wipes + amount);
  }

  void addMilk(int amount) {
    if (amount <= 0) return;
    setMilk(state.milk + amount);
  }

  CrecheStock _read(String activeId) {
    final id = crecheStockKey(activeId);
    final stored = _box.get(id);
    if (stored != null &&
        (activeId.isEmpty || stored.babyId.isEmpty || stored.babyId == activeId)) {
      return stored;
    }
    return CrecheStock(id: id, babyId: activeId);
  }

  void _write(CrecheStock stock) {
    if (!_open(HiveService.crecheStockBox)) {
      state = stock;
      return;
    }
    final babyId = stampBabyId(stock.babyId);
    final id = crecheStockKey(babyId);
    final value = stock.copyWith(id: id, babyId: babyId);
    _box.put(id, value);
    state = value;
    Attribution.touch(
      id,
      SyncCollections.crecheStock,
      user: ref.read(authSessionProvider),
    );
  }
}

bool _open(String name) {
  try {
    return Hive.isBoxOpen(name);
  } catch (_) {
    return false;
  }
}

final careOriginListProvider =
    NotifierProvider<CareOriginListNotifier, List<CareOrigin>>(
      CareOriginListNotifier.new,
    );

final crecheIntakeListProvider =
    NotifierProvider<CrecheIntakeListNotifier, List<CrecheIntake>>(
      CrecheIntakeListNotifier.new,
    );

final crecheStockProvider =
    NotifierProvider<CrecheStockNotifier, CrecheStock>(CrecheStockNotifier.new);
