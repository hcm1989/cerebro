import 'supabase_local.dart';

/// Supabase URL + anon (publishable) key.
/// Prefer `--dart-define`; gitignored `supabase_local.dart` is the fallback.
/// Never the service_role key. Never commit real keys.
///
/// flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
///
/// Hot reload does NOT pick up new dart-defines. Full Stop + Run required.
const _defineUrl = String.fromEnvironment('SUPABASE_URL');
const _defineKey = String.fromEnvironment('SUPABASE_ANON_KEY');

String get supabaseUrl {
  final defined = _defineUrl.trim();
  if (defined.isNotEmpty) return defined;
  return SupabaseLocal.supabaseUrl.trim();
}

String get supabaseAnonKey {
  final defined = _defineKey.trim();
  if (defined.isNotEmpty) return defined;
  return SupabaseLocal.supabaseAnonKey.trim();
}

bool get isSupabaseConfigured =>
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
