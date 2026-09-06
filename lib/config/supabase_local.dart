/// Optional local keys when you are not using --dart-define.
///
/// Leave empty in git. For secrets, prefer a gitignored `supabase.env.json`:
/// flutter run --dart-define-from-file=supabase.env.json
class SupabaseLocal {
  static const String supabaseUrl = '';
  static const String supabaseAnonKey = '';
}
