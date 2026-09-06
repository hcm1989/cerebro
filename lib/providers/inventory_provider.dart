import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/inventory_item.dart';
import 'hive_providers.dart';

class InventoryNotifier extends Notifier<List<InventoryItem>> {
  Box<InventoryItem> get _box => ref.read(inventoryBoxProvider);

  @override
  List<InventoryItem> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  InventoryItem? itemFor(InventoryKind kind) {
    for (final item in state) {
      if (item.kind == kind) return item;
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
    final id = existing?.id ?? kind.name;
    final next = InventoryItem(
      id: id,
      kind: kind,
      label: label ?? existing?.label ?? '',
      quantity: quantity < 0 ? 0 : quantity,
      lowThreshold: lowThreshold ??
          existing?.lowThreshold ??
          defaultLowThreshold(kind),
      updatedAt: now,
    );
    _box.put(id, next);
    state = _sorted(_box.values);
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
  void consume(InventoryKind kind, {int count = 1}) {
    if (count <= 0) return;
    final existing = itemFor(kind);
    if (existing == null) return;
    final next = existing.quantity - count;
    setQuantity(kind, next < 0 ? 0 : next);
  }

  List<InventoryItem> _sorted(Iterable<InventoryItem> values) {
    return values.toList()
      ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
  }
}

final inventoryListProvider =
    NotifierProvider<InventoryNotifier, List<InventoryItem>>(
      InventoryNotifier.new,
    );
