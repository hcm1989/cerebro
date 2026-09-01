import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../models/sync_meta.dart';
import 'hive_providers.dart';

class SyncMetaListNotifier extends Notifier<List<SyncMeta>> {
  Box<SyncMeta> get _box => ref.read(recordSyncBoxProvider);

  @override
  List<SyncMeta> build() {
    final box = _box;
    final sub = box.watch().listen((_) {
      state = _sorted(box.values);
    });
    ref.onDispose(sub.cancel);
    return _sorted(box.values);
  }

  void put(SyncMeta meta) {
    _box.put(meta.id, meta);
  }

  SyncMeta? get(String id) => _box.get(id);

  void remove(String id) {
    _box.delete(id);
  }

  /// Marks a local write (or tombstone) dirty so SyncService can push it.
  void markDirty({
    required String id,
    required String collection,
    String? createdById,
    String? createdByName,
    bool deleted = false,
    DateTime? updatedAt,
  }) {
    final existing = _box.get(id);
    put(
      SyncMeta(
        id: id,
        collection: collection,
        updatedAt: updatedAt ?? DateTime.now(),
        createdById: createdById ?? existing?.createdById ?? '',
        createdByName: createdByName ?? existing?.createdByName ?? '',
        deleted: deleted,
        dirty: true,
      ),
    );
  }

  List<SyncMeta> _sorted(Iterable<SyncMeta> values) {
    return values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
}

final syncMetaListProvider =
    NotifierProvider<SyncMetaListNotifier, List<SyncMeta>>(
      SyncMetaListNotifier.new,
    );
