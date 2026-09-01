import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/sync_status_provider.dart';
import '../providers/theme_settings_provider.dart';

class SyncStatusChip extends ConsumerWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    final night = ref.watch(themeSettingsProvider).nightMode;
    final l10n = AppLocalizations.of(context);
    final label = _label(l10n, status);
    final minTap = night ? 64.0 : 32.0;
    final scheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minTap, minWidth: minTap),
      child: ActionChip(
        onPressed: () {
          unawaited(ref.read(syncServiceProvider).syncNow());
        },
        avatar: Icon(_icon(status), size: 18, color: scheme.onSurface),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: night ? 16 : 13,
            height: 1.2,
            color: scheme.onSurface,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: night ? VisualDensity.comfortable : VisualDensity.compact,
        materialTapTargetSize: night
            ? MaterialTapTargetSize.padded
            : MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
        backgroundColor: scheme.surface,
      ),
    );
  }
}

String _label(AppLocalizations l10n, SyncStatus status) {
  switch (status) {
    case SyncStatus.synced:
      return l10n.syncSynced;
    case SyncStatus.syncing:
      return l10n.syncSyncing;
    case SyncStatus.offline:
    case SyncStatus.signedOut:
    case SyncStatus.error:
      return l10n.syncOffline;
  }
}

IconData _icon(SyncStatus status) {
  switch (status) {
    case SyncStatus.synced:
      return Icons.cloud_done_outlined;
    case SyncStatus.syncing:
      return Icons.cloud_sync_outlined;
    case SyncStatus.offline:
    case SyncStatus.signedOut:
    case SyncStatus.error:
      return Icons.cloud_off_outlined;
  }
}
