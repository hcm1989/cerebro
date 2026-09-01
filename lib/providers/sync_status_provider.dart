import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/sync_service.dart';
import 'auth_provider.dart';
import 'family_provider.dart';

export '../services/sync_service.dart' show SyncService, SyncStatus;

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    auth: ref.read(authServiceProvider),
    family: ref.read(familyServiceProvider),
  );
  service.start();
  ref.listen(authSessionProvider, (_, _) {
    unawaited(service.syncNow());
  });
  ref.listen(familyProvider, (_, _) {
    unawaited(service.syncNow());
  });
  ref.onDispose(service.dispose);
  return service;
});

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    final service = ref.watch(syncServiceProvider);
    final sub = service.statusChanges.listen(
      (status) {
        state = status;
      },
      onError: (_, _) {},
    );
    ref.onDispose(sub.cancel);
    return service.status;
  }
}

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(
  SyncStatusNotifier.new,
);
