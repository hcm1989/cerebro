import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/inventory_item.dart';
import '../utils/baby_scope.dart';
import 'baby_profile_provider.dart';
import 'hive_providers.dart';

class StockSharedNotifier extends Notifier<bool> {
  @override
  bool build() => isStockShared();

  void setShared(bool value) {
    writeStockShared(value);
    state = value;
  }
}

final stockSharedProvider =
    NotifierProvider<StockSharedNotifier, bool>(StockSharedNotifier.new);

class InventoryNotifier extends Notifier<List<InventoryItem>> {
  Box<InventoryItem> get _box => ref.read(inventoryBoxProvider);

  @override
  List<InventoryItem> build() {
    final shared = ref.watch(stockSharedProvider);
    final activeId = ref.watch(activeBabyIdProvider);
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values, shared: shared, activeId: activeId);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values, shared: shared, activeId: activeId);
  }

  String _idFor(InventoryKind kind) {
    if (isStockShared()) return kind.name;
    final babyId = readActiveBabyId();
    if (babyId.isEmpty) return kind.name;
    return '${kind.name}_$babyId';
  }

  String _babyIdForWrite() {
    if (isStockShared()) return '';
    return readActiveBabyId();
  }

  InventoryItem? itemFor(InventoryKind kind) {
    final id = _idFor(kind);
    for (final item in state) {
      if (item.id == id) return item;
    }
    if (isStockShared()) {
      for (final item in state) {
        if (item.kind == kind && item.babyId.isEmpty) return item;
      }
    }
    return null;
  }

  /// Creates or replaces the item for [kind]. Quantity is never negative.
  void setQuantity(
    InventoryKind kind,
    int quantity, {
    String? label,
    int? lowThreshold,
  }) {
    final now = DateTime.now();
    final existing = itemFor(kind);
    final id = existing?.id ?? _idFor(kind);
    final next = InventoryItem(
      id: id,
      kind: kind,
      label: label ?? existing?.label ?? '',
      quantity: quantity < 0 ? 0 : quantity,
      lowThreshold: lowThreshold ??
          existing?.lowThreshold ??
          defaultLowThreshold(kind),
      updatedAt: now,
      babyId: existing?.babyId.isNotEmpty == true
          ? existing!.babyId
          : _babyIdForWrite(),
    );
    _box.put(id, next);
    state = _sorted(
      _box.values,
      shared: isStockShared(),
      activeId: readActiveBabyId(),
    );
  }

  void addPack(InventoryKind kind, int amount) {
    if (amount <= 0) return;
    final existing = itemFor(kind);
    if (existing == null) {
      setQuantity(kind, amount);
      return;
    }
    setQuantity(kind, existing.quantity + amount);
  }

  /// No-op if stock was never set. Never goes below 0.
  /// Returns true when there was stock but not enough for [count].
  bool consume(InventoryKind kind, {int count = 1}) {
    if (count <= 0) return false;
    final existing = itemFor(kind);
    if (existing == null) return false;
    final insufficient = existing.quantity < count;
    final next = existing.quantity - count;
    setQuantity(kind, next < 0 ? 0 : next);
    return insufficient;
  }

  /// Puts units back after a logged diaper is deleted. No-op if unset.
  void restore(InventoryKind kind, {int count = 1}) {
    if (count <= 0) return;
    final existing = itemFor(kind);
    if (existing == null) return;
    setQuantity(kind, existing.quantity + count);
  }

  /// One diaper plus [wipesUsed] wipes. Wipes never go below 0.
  bool consumeDiaperChange({required int wipesUsed}) {
    consume(InventoryKind.diaper);
    return consume(InventoryKind.wipes, count: wipesUsed);
  }

  void restoreDiaperChange({required int wipesUsed}) {
    restore(InventoryKind.diaper);
    restore(InventoryKind.wipes, count: wipesUsed);
  }

  List<InventoryItem> _sorted(
    Iterable<InventoryItem> values, {
    required bool shared,
    required String activeId,
  }) {
    final filtered = values.where((item) {
      if (shared) return item.babyId.isEmpty;
      return item.babyId.isNotEmpty &&
          matchesActiveBaby(item.babyId, activeId);
    }).toList();
    return filtered..sort((a, b) => a.kind.index.compareTo(b.kind.index));
  }
}

final inventoryListProvider =
    NotifierProvider<InventoryNotifier, List<InventoryItem>>(
      InventoryNotifier.new,
    );
