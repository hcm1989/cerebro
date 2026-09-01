import 'package:hive/hive.dart';

import '../models/sync_meta.dart';
import 'auth_service.dart';
import 'hive_service.dart';

/// Local sync attribution. No-ops when `record_sync` is not open.
class Attribution {
  static Box<SyncMeta>? get _box {
    if (!Hive.isBoxOpen(HiveService.recordSyncBox)) return null;
    try {
      return Hive.box<SyncMeta>(HiveService.recordSyncBox);
    } catch (_) {
      return null;
    }
  }

  /// Writes [SyncMeta] for [id] with `dirty=true` and `updatedAt=now`.
  ///
  /// On add, pass [user] (or explicit createdBy). On update, omit them so the
  /// original creator is kept.
  static void touch(
    String id,
    String collection, {
    String? createdById,
    String? createdByName,
    DateTime? updatedAt,
    AuthUser? user,
  }) {
    final box = _box;
    if (box == null) return;
    final existing = box.get(id);
    box.put(
      id,
      SyncMeta(
        id: id,
        collection: collection,
        updatedAt: updatedAt ?? DateTime.now(),
        createdById: createdById ?? existing?.createdById ?? user?.id ?? '',
        createdByName:
            createdByName ?? existing?.createdByName ?? nameOf(user),
        deleted: false,
        dirty: true,
      ),
    );
  }

  /// Tombstone so SyncService can push a remote delete.
  static void markDeleted(String id, String collection) {
    final box = _box;
    if (box == null || id.isEmpty) return;
    final existing = box.get(id);
    box.put(
      id,
      SyncMeta(
        id: id,
        collection: collection,
        updatedAt: DateTime.now(),
        createdById: existing?.createdById ?? '',
        createdByName: existing?.createdByName ?? '',
        deleted: true,
        dirty: true,
      ),
    );
  }

  static String nameOf(AuthUser? user) {
    if (user == null) return '';
    final display = user.displayName?.trim() ?? '';
    if (display.isNotEmpty) return display;
    return user.email.trim();
  }

  /// History author text. Null when unsigned-in or there is no creator name.
  static String? youLabelFor({
    required String createdByName,
    String createdById = '',
    String? currentUserId,
    String? currentUserName,
    required String youLabel,
  }) {
    if (currentUserId == null || currentUserId.isEmpty) return null;
    if (createdByName.isEmpty && createdById.isEmpty) return null;
    final sameId = createdById.isNotEmpty && createdById == currentUserId;
    final sameName = createdByName.isNotEmpty &&
        currentUserName != null &&
        currentUserName.isNotEmpty &&
        createdByName == currentUserName;
    if (sameId || sameName) return youLabel;
    if (createdByName.isEmpty) return null;
    return createdByName;
  }
}
