import 'package:cerebro/config/supabase_config.dart';
import 'package:cerebro/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty dart-defines leave Supabase unconfigured', () {
    expect(SupabaseConfig.url, isEmpty);
    expect(SupabaseConfig.anonKey, isEmpty);
    expect(SupabaseConfig.isConfigured, isFalse);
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
