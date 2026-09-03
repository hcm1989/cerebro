import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_local.dart';

/// Supabase URL + anon (publishable) key only. Never the service_role key.
///
/// flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
///
/// Or gitignored file: copy supabase.env.json.example → supabase.env.json, then
/// flutter run --dart-define-from-file=supabase.env.json
class SupabaseConfig {
  const SupabaseConfig._();

  static const _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const _envUrlCamel = String.fromEnvironment('supabaseUrl');
  static const _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _envAnonKeyCamel = String.fromEnvironment('supabaseAnonKey');

  static bool _initialized = false;

  static String get supabaseUrl =>
      _firstNonEmpty([_envUrl, _envUrlCamel, SupabaseLocal.supabaseUrl]);

  static String get supabaseAnonKey => _firstNonEmpty([
    _envAnonKey,
    _envAnonKeyCamel,
    SupabaseLocal.supabaseAnonKey,
  ]);

  static String get url => supabaseUrl;
  static String get anonKey => supabaseAnonKey;

  static bool get isConfigured => isConfiguredFor(url, anonKey);

  static bool isConfiguredFor(String url, String anonKey) {
    return url.trim().isNotEmpty && anonKey.trim().isNotEmpty;
  }

  /// Call from [main] before runApp. Safe to call again (sign-in retry).
  static Future<bool> ensureInitialized() async {
    if (!isConfigured) return false;
    if (_initialized) {
      return clientOrNull() != null;
    }
    if (clientOrNull() != null) {
      _initialized = true;
      return true;
    }
    try {
      await Supabase.initialize(
        url: url.trim(),
        publishableKey: anonKey.trim(),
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
    if (!isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static String _firstNonEmpty(List<String> values) {
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }
}
