import 'package:hive/hive.dart';

import '../models/weight_entry.dart';
import '../utils/baby_scope.dart';
import 'hive_boxes.dart';
import 'hive_service.dart';

/// Assigns existing Hive rows to the current baby so history is kept.
void migrateExistingRowsToActiveBaby() {
  if (!Hive.isBoxOpen(HiveService.babyProfilesBox) ||
      !Hive.isBoxOpen(HiveService.settingsBox)) {
    return;
  }
  final babyId = _ensureActiveBaby();
  if (babyId.isEmpty) return;

  _mapFeedings(babyId);
  _mapSleeps(babyId);
  _mapDiapers(babyId);
  _mapWeights(babyId);
  _mapWaters(babyId);
  _mapNotes(babyId);
  _mapSymptoms(babyId);
  _mapMedications(babyId);
  _mapMilestones(babyId);
  _mapVaccines(babyId);
  _mapAppointments(babyId);
  _mapHeights(babyId);
  _mapCues(babyId);
  _mapSolids(babyId);
}

String _ensureActiveBaby() {
  final box = HiveBoxes.babyProfiles;
  var active = readActiveBabyId();
  if (active.isNotEmpty && box.containsKey(active)) return active;

  final current = box.get(HiveService.currentBabyProfileKey);
  if (current != null) {
    final id = current.id.isEmpty
        ? HiveService.currentBabyProfileKey
        : current.id;
    if (id != current.id || id != HiveService.currentBabyProfileKey) {
      box.put(id, current.copyWith(id: id));
    }
    if (id != HiveService.currentBabyProfileKey &&
        box.containsKey(HiveService.currentBabyProfileKey) &&
        id != HiveService.currentBabyProfileKey) {
      // Keep the original key so older code still finds the first baby.
    }
    writeActiveBabyId(id);
    return id;
  }

  if (box.isNotEmpty) {
    final first = box.values.first;
    writeActiveBabyId(first.id);
    return first.id;
  }
  return '';
}

void _mapFeedings(String babyId) {
  final box = HiveBoxes.feedings;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapSleeps(String babyId) {
  final box = HiveBoxes.sleeps;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapDiapers(String babyId) {
  final box = HiveBoxes.diapers;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapWeights(String babyId) {
  final box = HiveBoxes.weights;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    if (row.subject == WeightSubject.mother) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapWaters(String babyId) {
  final box = HiveBoxes.waters;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapNotes(String babyId) {
  final box = HiveBoxes.notes;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapSymptoms(String babyId) {
  final box = HiveBoxes.symptoms;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapMedications(String babyId) {
  final box = HiveBoxes.medications;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapMilestones(String babyId) {
  final box = HiveBoxes.milestones;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapVaccines(String babyId) {
  final box = HiveBoxes.vaccines;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapAppointments(String babyId) {
  final box = HiveBoxes.appointments;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapHeights(String babyId) {
  final box = HiveBoxes.heights;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapSolids(String babyId) {
  if (!Hive.isBoxOpen(HiveService.solidFoodsBox)) return;
  final box = HiveBoxes.solidFoods;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}

void _mapCues(String babyId) {
  if (!Hive.isBoxOpen(HiveService.sleepCuesBox)) return;
  final box = HiveBoxes.sleepCues;
  for (final key in box.keys.toList()) {
    final row = box.get(key);
    if (row == null || row.babyId.isNotEmpty) continue;
    box.put(key, row.copyWith(babyId: babyId));
  }
}
