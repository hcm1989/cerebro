import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_env.dart' as env;

export 'supabase_env.dart';

/// Initialize + client access for URL/anon key from [supabase_env.dart].
/// Never the service_role key.
class SupabaseConfig {
  const SupabaseConfig._();

  static bool _initialized = false;

  static String get supabaseUrl => env.supabaseUrl;
  static String get supabaseAnonKey => env.supabaseAnonKey;
  static String get url => env.supabaseUrl;
  static String get anonKey => env.supabaseAnonKey;

  static bool get isConfigured => env.isSupabaseConfigured;

  static bool isConfiguredFor(String url, String anonKey) {
    return url.trim().isNotEmpty && anonKey.trim().isNotEmpty;
  }

  /// Call from [main] before runApp. Safe to call again (sign-in retry).
  static Future<bool> ensureInitialized() async {
    if (!env.isSupabaseConfigured) return false;
    if (_initialized) {
      return clientOrNull() != null;
    }
    if (clientOrNull() != null) {
      _initialized = true;
      return true;
    }
    try {
      await Supabase.initialize(
        url: env.supabaseUrl,
        publishableKey: env.supabaseAnonKey,
      );
      _initialized = true;
      return true;
    } catch (_) {
      if (clientOrNull() != null) {
        _initialized = true;
        return true;
      }
      _initialized = false;
      return false;
    }
  }

  static SupabaseClient? clientOrNull() {
    if (!env.isSupabaseConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
