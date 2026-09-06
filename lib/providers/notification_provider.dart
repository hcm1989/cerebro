import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_service.dart';

/// Plugin wrapper only. Call [NotificationService.init] explicitly — never from build.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
