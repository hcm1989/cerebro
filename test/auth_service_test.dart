import 'package:cerebro/config/supabase_config.dart';
import 'package:cerebro/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty dart-defines leave Supabase unconfigured', () {
    expect(SupabaseConfig.url, isEmpty);
    expect(SupabaseConfig.anonKey, isEmpty);
    expect(SupabaseConfig.supabaseUrl, isEmpty);
    expect(SupabaseConfig.supabaseAnonKey, isEmpty);
    expect(SupabaseConfig.isConfigured, isFalse);
  });

  test('isConfigured passes only when URL and anon key are both present', () {
    expect(SupabaseConfig.isConfiguredFor('', ''), isFalse);
    expect(
      SupabaseConfig.isConfiguredFor('https://x.supabase.co', ''),
      isFalse,
    );
    expect(SupabaseConfig.isConfiguredFor('', 'anon-key'), isFalse);
    expect(
      SupabaseConfig.isConfiguredFor(
        '  https://x.supabase.co  ',
        '  eyJanon  ',
      ),
      isTrue,
    );
  });

  test('AuthService stays local-only when unconfigured', () async {
    final service = AuthService();
    expect(service.currentUser, isNull);
    expect(await service.authStateChanges.first, isNull);

    await expectLater(
      service.signIn('a@b.com', 'password'),
      throwsA(isA<AuthNotConfiguredException>()),
    );
    await expectLater(
      service.signUp('a@b.com', 'password', 'Nome'),
      throwsA(isA<AuthNotConfiguredException>()),
    );

    await service.signOut();
    expect(service.currentUser, isNull);
  });
}
