import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/baby_profile.dart';
import '../services/attribution.dart';
import '../services/hive_boxes.dart';
import '../services/hive_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_age.dart';
import '../utils/baby_scope.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'clock_provider.dart';
import 'hive_providers.dart';

const _uuid = Uuid();

class BabyListNotifier extends Notifier<List<BabyProfile>> {
  Box<BabyProfile> get _box => ref.read(babyProfileBoxProvider);

  @override
  List<BabyProfile> build() {
    if (!Hive.isBoxOpen(HiveService.babyProfilesBox)) return const [];
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  BabyProfile save(BabyProfile profile) {
    final isFirst = _box.isEmpty;
    var id = profile.id.trim();
    if (id.isEmpty) {
      id = isFirst ? HiveService.currentBabyProfileKey : _uuid.v4();
    }
    final isNew = !_box.containsKey(id);
    final familyId = profile.familyId ??
        HiveBoxes.settings.get(HiveService.familyIdKey) as String?;
    final value = profile.copyWith(
      id: id,
      birthDate: startOfLocalDay(profile.birthDate.toLocal()),
      dueDate: profile.dueDate == null
          ? null
          : startOfLocalDay(profile.dueDate!.toLocal()),
      familyId: familyId,
    );
    _box.put(id, value);
    state = _sorted(_box.values);
    if (isNew || readActiveBabyId().isEmpty) {
      ref.read(activeBabyIdProvider.notifier).setId(id);
    }
    Attribution.touch(
      id,
      SyncCollections.babyProfile,
      user: isNew ? ref.read(authSessionProvider) : null,
    );
    return value;
  }

  void remove(String id) {
    if (id.isEmpty || !_box.containsKey(id)) return;
    _box.delete(id);
    state = _sorted(_box.values);
    Attribution.markDeleted(id, SyncCollections.babyProfile);
    if (readActiveBabyId() == id) {
      final next = state.isEmpty ? '' : state.first.id;
      ref.read(activeBabyIdProvider.notifier).setId(next);
    }
  }

  List<BabyProfile> _sorted(Iterable<BabyProfile> values) {
    return values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }
}

class ActiveBabyIdNotifier extends Notifier<String> {
  @override
  String build() {
    if (!Hive.isBoxOpen(HiveService.babyProfilesBox)) {
      return readActiveBabyId();
    }
    final babies = ref.watch(babyListProvider);
    final stored = readActiveBabyId();
    if (stored.isNotEmpty) {
      for (final baby in babies) {
        if (baby.id == stored) return stored;
      }
    }
    if (babies.isEmpty) {
      if (stored.isNotEmpty) writeActiveBabyId('');
      return '';
    }
    writeActiveBabyId(babies.first.id);
    return babies.first.id;
  }

  void setId(String id) {
    writeActiveBabyId(id);
    state = id;
  }
}

final babyListProvider =
    NotifierProvider<BabyListNotifier, List<BabyProfile>>(BabyListNotifier.new);

final activeBabyIdProvider =
    NotifierProvider<ActiveBabyIdNotifier, String>(ActiveBabyIdNotifier.new);

final babyProfileProvider = Provider<BabyProfile?>((ref) {
  final id = ref.watch(activeBabyIdProvider);
  final babies = ref.watch(babyListProvider);
  if (babies.isEmpty) return null;
  for (final baby in babies) {
    if (baby.id == id) return baby;
  }
  return babies.first;
});

final babyAgeProvider = Provider<BabyAge?>((ref) {
  final profile = ref.watch(babyProfileProvider);
  if (profile == null) return null;
  final now = ref.watch(appClockProvider);
  return BabyAge.compute(profile, now: now);
});
