import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/formula_stock.dart';
import '../utils/baby_scope.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';
import 'inventory_provider.dart';

class FormulaStockNotifier extends Notifier<FormulaStock?> {
  Box<FormulaStock> get _box => ref.read(formulaStockBoxProvider);

  @override
  FormulaStock? build() {
    final shared = ref.watch(stockSharedProvider);
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _pick(box.values, shared: shared, activeId: activeId);
    });
    ref.onDispose(sub.cancel);
    return _pick(box.values, shared: shared, activeId: activeId);
  }

  String _idFor() {
    if (isStockShared()) return 'formula';
    final babyId = readActiveBabyId();
    if (babyId.isEmpty) return 'formula';
    return 'formula_$babyId';
  }

  String _babyIdForWrite() {
    if (isStockShared()) return '';
    return readActiveBabyId();
  }

  FormulaStock? _pick(
    Iterable<FormulaStock> values, {
    required bool shared,
    required String activeId,
  }) {
    final id = shared
        ? 'formula'
        : (activeId.isEmpty ? 'formula' : 'formula_$activeId');
    for (final item in values) {
      if (item.id == id) return item;
    }
    if (shared) {
      for (final item in values) {
        if (item.babyId.isEmpty) return item;
      }
      return null;
    }
    for (final item in values) {
      if (item.babyId.isNotEmpty && matchesActiveBaby(item.babyId, activeId)) {
        return item;
      }
    }
    return null;
  }

  FormulaStock _existingOrNew() {
    final existing = state;
    if (existing != null) return existing;
    return FormulaStock(
      id: _idFor(),
      closedCans: 0,
      openCanRemainingGrams: 0,
      gramsPerCan: FormulaStock.defaultGramsPerCan,
      scoopGrams: FormulaStock.defaultScoopGrams,
      mlPerScoop: FormulaStock.defaultMlPerScoop,
      updatedAt: DateTime.now(),
      babyId: _babyIdForWrite(),
    );
  }

  void _put(FormulaStock stock) {
    final next = stock.copyWith(updatedAt: DateTime.now());
    _box.put(next.id, next);
    state = next;
  }

  void setClosedCans(int value) {
    final clamped = value < 0 ? 0 : value;
    _put(_existingOrNew().copyWith(closedCans: clamped));
  }

  void setOpenRemainingGrams(double value) {
    final current = _existingOrNew();
    final perCan = current.effectiveGramsPerCan.toDouble();
    var remaining = value;
    if (remaining < 0) remaining = 0;
    if (remaining > perCan) remaining = perCan;
    _put(current.copyWith(openCanRemainingGrams: remaining));
  }

  void setGramsPerCan(int value) {
    final current = _existingOrNew();
    var perCan = value;
    if (perCan < FormulaStock.minGramsPerCan) {
      perCan = FormulaStock.minGramsPerCan;
    }
    if (perCan > FormulaStock.maxGramsPerCan) {
      perCan = FormulaStock.maxGramsPerCan;
    }
    var remaining = current.openCanRemainingGrams;
    if (remaining > perCan) remaining = perCan.toDouble();
    _put(
      current.copyWith(gramsPerCan: perCan, openCanRemainingGrams: remaining),
    );
  }

  void setScoopGrams(double value) {
    final current = _existingOrNew();
    var scoop = (value * 10).round() / 10;
    if (scoop < 0.1) scoop = 0.1;
    if (scoop > 30) scoop = 30;
    _put(current.copyWith(scoopGrams: scoop));
  }

  void setMlPerScoop(int value) {
    final current = _existingOrNew();
    var ml = value;
    if (ml < 1) ml = 1;
    if (ml > 300) ml = 300;
    _put(current.copyWith(mlPerScoop: ml));
  }

  void addPack(int amount) {
    if (amount <= 0) return;
    final current = _existingOrNew();
    _put(current.copyWith(closedCans: current.closedCans + amount));
  }

  /// No-op if stock was never set. Never goes below 0.
  /// [preparedMl] is mixed milk. Powder grams = ml * scoopGrams / mlPerScoop.
  /// Returns true when there was stock but not enough powder.
  bool consume(int preparedMl) {
    if (preparedMl <= 0) return false;
    final existing = state;
    if (existing == null) return false;
    final result = existing.consumePreparedMl(preparedMl);
    _put(result.stock);
    return result.insufficient;
  }

  /// Puts powder back after a bottle is deleted or reduced. No-op if unset.
  void restore(int preparedMl) {
    if (preparedMl <= 0) return;
    final existing = state;
    if (existing == null) return;
    _put(existing.restorePreparedMl(preparedMl));
  }
}

final formulaStockProvider =
    NotifierProvider<FormulaStockNotifier, FormulaStock?>(
      FormulaStockNotifier.new,
    );
