import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/baby_profile.dart';
import '../services/attribution.dart';
import '../services/hive_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_age.dart';
import '../utils/date_utils.dart';
import 'auth_provider.dart';
import 'clock_provider.dart';
import 'hive_providers.dart';

class BabyProfileNotifier extends Notifier<BabyProfile?> {
  Box<BabyProfile> get _box => ref.read(babyProfileBoxProvider);

  @override
  BabyProfile? build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = box.get(HiveService.currentBabyProfileKey);
    });
    ref.onDispose(sub.cancel);
    return box.get(HiveService.currentBabyProfileKey);
  }

  void save(BabyProfile profile) {
    final isNew = !_box.containsKey(HiveService.currentBabyProfileKey);
    final value = profile.copyWith(
      id: HiveService.currentBabyProfileKey,
      birthDate: startOfLocalDay(profile.birthDate.toLocal()),
      dueDate: profile.dueDate == null
          ? null
          : startOfLocalDay(profile.dueDate!.toLocal()),
    );
    _box.put(HiveService.currentBabyProfileKey, value);
    state = value;
    Attribution.touch(
      HiveService.currentBabyProfileKey,
      SyncCollections.babyProfile,
      user: isNew ? ref.read(authSessionProvider) : null,
    );
  }

  void remove() {
    _box.delete(HiveService.currentBabyProfileKey);
    state = null;
    Attribution.markDeleted(
      HiveService.currentBabyProfileKey,
      SyncCollections.babyProfile,
    );
  }
}

final babyProfileProvider =
    NotifierProvider<BabyProfileNotifier, BabyProfile?>(
      BabyProfileNotifier.new,
    );

final babyAgeProvider = Provider<BabyAge?>((ref) {
  final profile = ref.watch(babyProfileProvider);
  if (profile == null) return null;
  final now = ref.watch(appClockProvider);
  return BabyAge.compute(profile, now: now);
});
