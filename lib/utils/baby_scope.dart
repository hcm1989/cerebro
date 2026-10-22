import 'package:hive/hive.dart';

import '../services/hive_boxes.dart';
import '../services/hive_service.dart';

String readActiveBabyId() {
  if (!Hive.isBoxOpen(HiveService.settingsBox)) return '';
  final raw = HiveBoxes.settings.get(HiveService.activeBabyIdKey);
  if (raw is String) return raw;
  return '';
}

void writeActiveBabyId(String id) {
  if (!Hive.isBoxOpen(HiveService.settingsBox)) return;
  HiveBoxes.settings.put(HiveService.activeBabyIdKey, id);
}

bool isStockShared() {
  if (!Hive.isBoxOpen(HiveService.settingsBox)) return true;
  final raw = HiveBoxes.settings.get(HiveService.stockSharedKey);
  if (raw is bool) return raw;
  return true;
}

void writeStockShared(bool value) {
  if (!Hive.isBoxOpen(HiveService.settingsBox)) return;
  HiveBoxes.settings.put(HiveService.stockSharedKey, value);
}

bool matchesActiveBaby(String recordBabyId, String activeId) {
  if (activeId.isEmpty) return true;
  return recordBabyId.isEmpty || recordBabyId == activeId;
}

List<T> forActiveBaby<T>(
  Iterable<T> values,
  String Function(T value) babyIdOf,
  String activeId,
) {
  if (activeId.isEmpty) return values.toList();
  return [
    for (final value in values)
      if (matchesActiveBaby(babyIdOf(value), activeId)) value,
  ];
}

String stampBabyId(String existing) {
  if (existing.isNotEmpty) return existing;
  return readActiveBabyId();
}

String babyFirstName(String name, String fallback) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return fallback;
  return trimmed.split(RegExp(r'\s+')).first;
}
