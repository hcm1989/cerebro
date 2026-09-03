import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'config/supabase_config.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  // flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  // or: flutter run --dart-define-from-file=supabase.env.json
  try {
    await SupabaseConfig.ensureInitialized();
  } catch (_) {
    // Tests and hosts without a backend still start (Hive local-only).
  }
  try {
    await NotificationService().init();
  } catch (_) {
    // Tests and hosts without the plugin still start.
  }
  runApp(const ProviderScope(child: CerebroApp()));
}
