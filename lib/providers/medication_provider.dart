import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/medication.dart';
import '../services/attribution.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';
import '../services/remote_mappers.dart';
import '../utils/baby_scope.dart';
import '../utils/medication_reminder.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';
import 'notification_provider.dart';

const _uuid = Uuid();

class MedicationListNotifier extends Notifier<List<Medication>> {
  Box<Medication> get _box => ref.read(medicationBoxProvider);

  @override
  List<Medication> build() {
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, activeId);
  }

  void add(Medication medication) {
    final id = medication.id.isEmpty ? _uuid.v4() : medication.id;
    var value = medication.copyWith(
      id: id,
      babyId: stampBabyId(medication.babyId),
    );
    value = _withReminderId(value);
    _box.put(id, value);
    Attribution.touch(
      id,
      SyncCollections.medication,
      user: ref.read(authSessionProvider),
    );
    unawaited(_syncDailyReminder(value));
  }

  void update(Medication medication) {
    if (medication.id.isEmpty || !_box.containsKey(medication.id)) {
      return;
    }
    final value = _withReminderId(medication);
    _box.put(medication.id, value);
    Attribution.touch(medication.id, SyncCollections.medication);
    unawaited(_syncDailyReminder(value));
  }

  void remove(String id) {
    unawaited(ref.read(notificationServiceProvider).cancelDailyMedication(id));
    _box.delete(id);
    Attribution.markDeleted(id, SyncCollections.medication);
  }

  Medication _withReminderId(Medication medication) {
    if (!medication.reminderEnabled) {
      return medication.copyWith(reminderId: null);
    }
    final id = NotificationService.idForDailyMedication(medication.id);
    if (medication.reminderId == id) return medication;
    return medication.copyWith(reminderId: id);
  }

  bool _portuguese() {
    try {
      if (!Hive.isBoxOpen(HiveService.settingsBox)) return false;
      final raw = Hive.box<dynamic>(HiveService.settingsBox)
          .get(HiveService.localeKey);
      return raw == 'pt_PT' || raw == 'pt';
    } catch (_) {
      return false;
    }
  }

  Future<void> _syncDailyReminder(Medication medication) async {
    try {
      final service = ref.read(notificationServiceProvider);
      final portuguese = _portuguese();
      if (!medication.reminderEnabled || medication.reminderMinutes == null) {
        await service.cancelDailyMedication(medication.id);
        return;
      }
      await service.cancelDailyMedication(medication.id);
      await service.scheduleDailyMedication(
        id: medication.id,
        title: portuguese ? 'Medicamento' : 'Medication',
        body: medicationReminderBody(medication, portuguese: portuguese),
        minutesFromMidnight: medication.reminderMinutes!,
      );
    } catch (_) {
      return;
    }
  }

  List<Medication> _sorted(Iterable<Medication> values, String activeId) {
    final filtered = forActiveBaby(values, (e) => e.babyId, activeId);
    return filtered..sort((a, b) => b.at.compareTo(a.at));
  }
}

final medicationListProvider =
    NotifierProvider<MedicationListNotifier, List<Medication>>(
      MedicationListNotifier.new,
    );
