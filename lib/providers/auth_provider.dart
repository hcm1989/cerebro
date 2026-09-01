import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthSessionNotifier extends Notifier<AuthUser?> {
  @override
  AuthUser? build() {
    final service = ref.watch(authServiceProvider);
    final sub = service.authStateChanges.listen(
      (user) {
        state = user;
      },
      onError: (_, _) {},
    );
    ref.onDispose(sub.cancel);
    return service.currentUser;
  }

  Future<AuthUser?> signIn(String email, String password) async {
    final user = await ref.read(authServiceProvider).signIn(email, password);
    state = user;
    return user;
  }

  Future<AuthUser?> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    final user = await ref.read(authServiceProvider).signUp(
      email,
      password,
      displayName,
    );
    state = user ?? ref.read(authServiceProvider).currentUser;
    return state;
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    state = null;
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthUser?>(
  AuthSessionNotifier.new,
);
