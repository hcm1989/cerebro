import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  try {
    await NotificationService().init();
  } catch (_) {
    // Tests and hosts without the plugin still start.
  }
  runApp(const ProviderScope(child: CerebroApp()));
}
