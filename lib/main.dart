import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/supabase_env.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  // flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
  if (isSupabaseConfigured) {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey,
      );
    } catch (_) {
      // Hive stays the offline cache if the client cannot start.
    }
  }
  try {
    await NotificationService().init();
  } catch (_) {
    // Tests and hosts without the plugin still start.
  }
  runApp(const ProviderScope(child: CerebroApp()));
}
