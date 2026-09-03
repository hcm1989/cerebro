import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class AuthNotConfiguredException implements Exception {
  const AuthNotConfiguredException();

  @override
  String toString() => 'Supabase is not configured.';
}

class AuthUser {
  const AuthUser({required this.id, required this.email, this.displayName});

  final String id;
  final String email;
  final String? displayName;

  @override
  bool operator ==(Object other) {
    return other is AuthUser &&
        other.id == id &&
        other.email == email &&
        other.displayName == displayName;
  }

  @override
  int get hashCode => Object.hash(id, email, displayName);
}

class AuthService {
  AuthService({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  SupabaseClient? get _client {
    if (_clientOverride != null) return _clientOverride;
    return SupabaseConfig.clientOrNull();
  }

  AuthUser? get currentUser => _mapUser(_client?.auth.currentUser);

  Stream<AuthUser?> get authStateChanges async* {
    final client = _client;
    if (client == null) {
      yield null;
      return;
    }
    yield _mapUser(client.auth.currentUser);
    yield* client.auth.onAuthStateChange.map(
      (data) => _mapUser(data.session?.user),
    );
  }

  Future<AuthUser?> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    final client = await _requireClient();
    final name = displayName.trim();
    final response = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: name.isEmpty ? null : {'display_name': name},
    );
    return _mapUser(response.user ?? client.auth.currentUser);
  }

  Future<AuthUser?> signIn(String email, String password) async {
    final client = await _requireClient();
    final response = await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    return _mapUser(response.user ?? client.auth.currentUser);
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  Future<SupabaseClient> _requireClient() async {
    final override = _clientOverride;
    if (override != null) return override;
    if (!SupabaseConfig.isConfigured) {
      throw const AuthNotConfiguredException();
    }
    await SupabaseConfig.ensureInitialized();
    final client = SupabaseConfig.clientOrNull();
    if (client == null) {
      throw const AuthNotConfiguredException();
    }
    return client;
  }

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      displayName: _displayName(user),
    );
  }

  String? _displayName(User user) {
    final meta = user.userMetadata;
    if (meta == null) return null;
    for (final key in ['display_name', 'full_name', 'name']) {
      final value = meta[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
