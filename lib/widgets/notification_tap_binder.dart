import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/notification_service.dart';
import '../utils/medication_reminder.dart';

/// Routes a tapped/launch notification payload to Health or the medication form.
class NotificationTapBinder extends StatefulWidget {
  const NotificationTapBinder({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  @override
  State<NotificationTapBinder> createState() => _NotificationTapBinderState();
}

class _NotificationTapBinderState extends State<NotificationTapBinder> {
  @override
  void initState() {
    super.initState();
    notificationLaunchPayload.addListener(_onPayload);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPayload());
  }

  @override
  void dispose() {
    notificationLaunchPayload.removeListener(_onPayload);
    super.dispose();
  }

  void _onPayload() {
    final payload = notificationLaunchPayload.value;
    if (payload == null || payload.isEmpty) return;
    notificationLaunchPayload.value = null;
    if (payload == NotificationService.weeklyReportPayload) {
      widget.router.push('/weekly-report');
      return;
    }
    final id = medicationIdFromPayload(payload);
    if (id == null) {
      widget.router.push('/health');
      return;
    }
    widget.router.push('/medication?id=${Uri.encodeQueryComponent(id)}');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
