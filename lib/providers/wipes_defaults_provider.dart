import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/diaper.dart';
import '../models/wipes_defaults.dart';
import '../services/hive_service.dart';
import 'hive_providers.dart';

class WipesDefaultsNotifier extends Notifier<WipesDefaults> {
  Box<dynamic>? get _boxOrNull {
    if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
    return ref.read(settingsBoxProvider);
  }

  @override
  WipesDefaults build() {
    final box = _boxOrNull;
    if (box == null) return const WipesDefaults();
    return WipesDefaults(
      wet: _asInt(
        box.get(HiveService.wipesDefaultWetKey),
        WipesDefaults.fallbackWet,
      ),
      dirty: _asInt(
        box.get(HiveService.wipesDefaultDirtyKey),
        WipesDefaults.fallbackDirty,
      ),
      both: _asInt(
        box.get(HiveService.wipesDefaultBothKey),
        WipesDefaults.fallbackBoth,
      ),
    );
  }

  void setForKind(DiaperKind kind, int value) {
    final n = value < 0 ? 0 : value;
    state = switch (kind) {
      DiaperKind.wet => state.copyWith(wet: n),
      DiaperKind.dirty => state.copyWith(dirty: n),
      DiaperKind.both => state.copyWith(both: n),
    };
    final key = switch (kind) {
      DiaperKind.wet => HiveService.wipesDefaultWetKey,
      DiaperKind.dirty => HiveService.wipesDefaultDirtyKey,
      DiaperKind.both => HiveService.wipesDefaultBothKey,
    };
    _boxOrNull?.put(key, n);
  }

  static int _asInt(dynamic raw, int fallback) {
    if (raw is int) return raw < 0 ? 0 : raw;
    if (raw is num) {
      final n = raw.toInt();
      return n < 0 ? 0 : n;
    }
    return fallback;
  }
}

final wipesDefaultsProvider =
    NotifierProvider<WipesDefaultsNotifier, WipesDefaults>(
      WipesDefaultsNotifier.new,
    );
