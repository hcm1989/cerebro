import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:uuid/uuid.dart';

import '../config/supabase_config.dart';
import '../models/family.dart';
import 'auth_service.dart';
import 'hive_boxes.dart';
import 'hive_service.dart';

const _uuid = Uuid();
const _inviteAlphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

class FamilyInviteException implements Exception {
  const FamilyInviteException();

  @override
  String toString() => 'Invalid invite code.';
}

class FamilyNotSignedInException implements Exception {
  const FamilyNotSignedInException();

  @override
  String toString() => FamilyService.signInFirstMessage;
}

class FamilyPermissionException implements Exception {
  const FamilyPermissionException();

  @override
  String toString() => 'Only the owner can remove members.';
}

class FamilyAlreadyExistsException implements Exception {
  const FamilyAlreadyExistsException();

  @override
  String toString() => 'Already in a family.';
}

class FamilyMissingTableException implements Exception {
  const FamilyMissingTableException([this.table = 'families']);

  final String table;

  @override
  String toString() => FamilyService.missingFamiliesTableMessage;
}

class FamilyRlsException implements Exception {
  const FamilyRlsException({this.code, this.message = '', this.details});

  final String? code;
  final String message;
  final String? details;

  @override
  String toString() => FamilyService.userFacingMessage(this);
}

class FamilyRemoteException implements Exception {
  const FamilyRemoteException({this.code, this.message = '', this.details});

  final String? code;
  final String message;
  final String? details;

  factory FamilyRemoteException.from(Object error) {
    if (error is PostgrestException) {
      return FamilyRemoteException(
        code: error.code,
        message: error.message,
        details: _joinDetails(error.details, error.hint),
      );
    }
    if (error is AuthException) {
      return FamilyRemoteException(
        code: error.statusCode,
        message: error.message,
      );
    }
    return FamilyRemoteException(message: error.toString());
  }

  @override
  String toString() => FamilyService.userFacingMessage(this);
}

String? _joinDetails(Object? details, String? hint) {
  final parts = <String>[];
  final detailText = details?.toString().trim() ?? '';
  if (detailText.isNotEmpty) parts.add(detailText);
  final hintText = hint?.trim() ?? '';
  if (hintText.isNotEmpty) parts.add(hintText);
  if (parts.isEmpty) return null;
  return parts.join(' — ');
}

class FamilyService {
  FamilyService({
    SupabaseClient? client,
    Box<FamilyCache>? familyBox,
    Box<dynamic>? settingsBox,
    AuthUser? Function()? currentUser,
    Random? random,
  }) : _clientOverride = client,
       _familyBoxOverride = familyBox,
       _settingsBoxOverride = settingsBox,
       _currentUserFn = currentUser,
       _rng = random;

  final SupabaseClient? _clientOverride;
  final Box<FamilyCache>? _familyBoxOverride;
  final Box<dynamic>? _settingsBoxOverride;
  final AuthUser? Function()? _currentUserFn;
  final Random? _rng;

  Family? _family;
  List<FamilyMember> _members = const [];

  SupabaseClient? get _client {
    if (_clientOverride != null) return _clientOverride;
    return SupabaseConfig.clientOrNull();
  }

  Box<FamilyCache>? get _familyBox {
    if (_familyBoxOverride != null) return _familyBoxOverride;
    try {
      if (!Hive.isBoxOpen(HiveService.familiesBox)) return null;
      return HiveBoxes.families;
    } catch (_) {
      return null;
    }
  }

  Box<dynamic>? get _settingsBox {
    if (_settingsBoxOverride != null) return _settingsBoxOverride;
    try {
      if (!Hive.isBoxOpen(HiveService.settingsBox)) return null;
      return HiveBoxes.settings;
    } catch (_) {
      return null;
    }
  }

  AuthUser? get _signedInUser {
    final fn = _currentUserFn;
    if (fn != null) return fn();
    try {
      return AuthService(client: _client).currentUser;
    } catch (_) {
      return null;
    }
  }

  Family? get cachedFamily {
    if (_family != null) return _family;
    final cache = _familyBox?.get(HiveService.currentFamilyKey);
    if (cache != null) {
      _family = cache.toFamily();
      return _family;
    }
    return null;
  }

  List<FamilyMember> get cachedMembers => List.unmodifiable(_members);

  /// 8 uppercase A–Z / 0–9 characters.
  static String generateInviteCode([Random? random]) {
    final rng = random ?? Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 8; i++) {
      buffer.write(_inviteAlphabet[rng.nextInt(_inviteAlphabet.length)]);
    }
    return buffer.toString();
  }

  static String normalizeInviteCode(String code) {
    return code.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
  }

  /// Accepts 6–8 uppercase alphanumeric characters.
  static bool isValidInviteCode(String code) {
    final normalized = normalizeInviteCode(code);
    if (normalized.length < 6 || normalized.length > 8) return false;
    return RegExp(r'^[A-Z0-9]+$').hasMatch(normalized);
  }

  static bool canRemoveMember({
    required String actorUserId,
    required String ownerUserId,
    required String targetUserId,
  }) {
    if (actorUserId.isEmpty || ownerUserId.isEmpty || targetUserId.isEmpty) {
      return false;
    }
    if (actorUserId != ownerUserId) return false;
    if (targetUserId == ownerUserId) return false;
    return true;
  }

  static const signInFirstMessage = 'Inicie sessão primeiro';
  static const missingFamiliesTableMessage =
      'Tabela families em falta no Supabase';

  Future<Family> createFamily(
    AuthUser owner,
    String babyProfileId, {
    String? name,
  }) async {
    debugPrint('FamilyService.createFamily owner=${owner.id}');
    if (owner.id.trim().isEmpty) {
      throw const FamilyNotSignedInException();
    }

    final client = _client;
    final sessionUser = client?.auth.currentUser;
    if (client != null && sessionUser == null) {
      throw const FamilyNotSignedInException();
    }

    try {
      final existing = await loadCurrentFamily(user: owner);
      if (existing != null) return existing;
    } catch (error, stack) {
      debugPrint('FamilyService.createFamily loadCurrentFamily: $error');
      Error.throwWithStackTrace(_mapRemoteError(error), stack);
    }

    final actor = _actorForInsert(owner, sessionUser);
    final familyName = _familyName(actor, name);
    final babyId = babyProfileId.trim().isEmpty
        ? HiveService.currentBabyProfileKey
        : babyProfileId.trim();

    Family family;
    if (client != null) {
      try {
        family = await _insertRemoteFamily(
          client: client,
          owner: actor,
          name: familyName,
          babyProfileId: babyId,
        );
      } catch (error, stack) {
        debugPrint('FamilyService.createFamily insert: $error');
        Error.throwWithStackTrace(_mapRemoteError(error), stack);
      }
    } else {
      family = Family(
        id: _uuid.v4(),
        name: familyName,
        inviteCode: generateInviteCode(_rng),
        ownerUserId: actor.id,
        babyProfileId: babyId,
      );
    }

    _members = [_ownerMember(actor)];
    _writeCache(family);
    return family;
  }

  Future<Family> joinWithCode(String code, {AuthUser? user}) async {
    final actor = user ?? _signedInUser;
    if (actor == null) throw const FamilyNotSignedInException();
    if (!isValidInviteCode(code)) throw const FamilyInviteException();

    final normalized = normalizeInviteCode(code);
    Family? existing;
    try {
      existing = await loadCurrentFamily(user: actor);
    } catch (error, stack) {
      Error.throwWithStackTrace(_mapRemoteError(error), stack);
    }
    if (existing != null) {
      if (existing.inviteCode == normalized) return existing;
      throw const FamilyAlreadyExistsException();
    }

    final client = _client;
    if (client == null) throw const AuthNotConfiguredException();
    if (client.auth.currentUser == null) {
      throw const FamilyNotSignedInException();
    }

    Object? row;
    try {
      final result = await client.rpc(
        'lookup_family_by_invite',
        params: {'code': normalized},
      );
      if (result is List) {
        row = result.isEmpty ? null : result.first;
      } else {
        row = result;
      }
    } catch (error, stack) {
      Error.throwWithStackTrace(_mapRemoteError(error), stack);
    }
    if (row is! Map) throw const FamilyInviteException();

    final family = _familyFromRow(Map<dynamic, dynamic>.from(row));
    try {
      await client.from('family_members').insert({
        'family_id': family.id,
        'user_id': actor.id,
        'display_name': _labelFor(actor),
        'role': FamilyRole.member.name,
      });
    } catch (error, stack) {
      if (!_isUniqueViolation(error)) {
        Error.throwWithStackTrace(_mapRemoteError(error), stack);
      }
    }

    _writeCache(family);
    try {
      _members = await listMembers(familyId: family.id);
    } catch (_) {
      _members = [
        FamilyMember(
          userId: actor.id,
          displayName: _labelFor(actor),
          role: FamilyRole.member,
        ),
      ];
    }
    return family;
  }

  Future<List<FamilyMember>> listMembers({String? familyId}) async {
    final id = familyId ?? cachedFamily?.id;
    if (id == null || id.isEmpty) {
      _members = const [];
      return _members;
    }

    final client = _client;
    if (client == null) {
      if (_members.isNotEmpty) return List.unmodifiable(_members);
      final family = cachedFamily;
      if (family == null) return const [];
      _members = [
        FamilyMember(
          userId: family.ownerUserId,
          displayName: '',
          role: FamilyRole.owner,
        ),
      ];
      return List.unmodifiable(_members);
    }

    final rows = await client
        .from('family_members')
        .select()
        .eq('family_id', id);
    final members = <FamilyMember>[];
    for (final row in rows) {
      members.add(_memberFromRow(row));
    }
    members.sort((a, b) {
      if (a.isOwner != b.isOwner) return a.isOwner ? -1 : 1;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
    _members = members;
    return List.unmodifiable(_members);
  }

  Future<void> removeMember(
    String userId, {
    AuthUser? actor,
    String? familyId,
  }) async {
    final family = cachedFamily;
    final id = familyId ?? family?.id;
    if (id == null || family == null) return;

    final signedIn = actor ?? _signedInUser;
    if (signedIn == null) throw const FamilyNotSignedInException();
    if (!canRemoveMember(
      actorUserId: signedIn.id,
      ownerUserId: family.ownerUserId,
      targetUserId: userId,
    )) {
      throw const FamilyPermissionException();
    }

    final client = _client;
    if (client != null) {
      await client
          .from('family_members')
          .delete()
          .eq('family_id', id)
          .eq('user_id', userId);
    }
    _members = _members.where((member) => member.userId != userId).toList();
  }

  Future<Family?> loadCurrentFamily({AuthUser? user}) async {
    final client = _client;
    final actor = user ?? _signedInUser;
    if (client == null || actor == null) return cachedFamily;

    final rows = await client
        .from('family_members')
        .select('family_id')
        .eq('user_id', actor.id)
        .limit(1);
    if (rows.isEmpty) return cachedFamily;

    final familyId = '${rows.first['family_id'] ?? ''}';
    if (familyId.isEmpty) return cachedFamily;

    final familyRow = await client
        .from('families')
        .select()
        .eq('id', familyId)
        .maybeSingle();
    if (familyRow == null) return cachedFamily;

    final family = _familyFromRow(familyRow);
    _writeCache(family);
    return family;
  }

  /// Insert a `families` row, then the signed-in user as owner in
  /// `family_members`. Never UPDATE — the row does not exist yet.
  Future<Family> _insertRemoteFamily({
    required SupabaseClient client,
    required AuthUser owner,
    required String name,
    required String babyProfileId,
  }) async {
    Object? lastError;
    Family? created;
    for (var attempt = 0; attempt < 8; attempt++) {
      final family = Family(
        id: _uuid.v4(),
        name: name,
        inviteCode: generateInviteCode(_rng),
        ownerUserId: owner.id,
        babyProfileId: babyProfileId,
      );
      try {
        await client.from('families').insert({
          'id': family.id,
          'name': family.name,
          'invite_code': family.inviteCode,
          'owner_user_id': family.ownerUserId,
          'baby_profile_id': family.babyProfileId,
        });
        created = family;
        break;
      } catch (error) {
        lastError = error;
        if (!_isUniqueViolation(error)) rethrow;
      }
    }
    if (created == null) {
      throw lastError ?? const FamilyInviteException();
    }

    try {
      await client.from('family_members').insert({
        'family_id': created.id,
        'user_id': owner.id,
        'display_name': _labelFor(owner),
        'role': FamilyRole.owner.name,
      });
    } catch (error) {
      if (!_isUniqueViolation(error)) rethrow;
    }
    return created;
  }

  void _writeCache(Family family) {
    _family = family;
    _familyBox?.put(HiveService.currentFamilyKey, family.toCache());
    _settingsBox?.put(HiveService.familyIdKey, family.id);
    _settingsBox?.put(HiveService.inviteCodeKey, family.inviteCode);
  }

  void _clearCache() {
    _family = null;
    _members = const [];
    _familyBox?.delete(HiveService.currentFamilyKey);
    _settingsBox?.delete(HiveService.familyIdKey);
    _settingsBox?.delete(HiveService.inviteCodeKey);
  }

  /// Detach this device from the family. Non-owners also drop their
  /// `family_members` row. Owner stays owner remotely.
  Future<void> leaveFamily({AuthUser? actor}) async {
    final family = cachedFamily;
    final signedIn = actor ?? _signedInUser;
    if (family == null || signedIn == null) {
      _clearCache();
      return;
    }
    final client = _client;
    if (client != null && signedIn.id != family.ownerUserId) {
      await client
          .from('family_members')
          .delete()
          .eq('family_id', family.id)
          .eq('user_id', signedIn.id);
    }
    _clearCache();
  }

  String _familyName(AuthUser owner, String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
    return _labelFor(owner);
  }

  String _labelFor(AuthUser user) {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    if (user.email.trim().isNotEmpty) return user.email.trim();
    return user.id;
  }

  FamilyMember _ownerMember(AuthUser owner) {
    return FamilyMember(
      userId: owner.id,
      displayName: _labelFor(owner),
      role: FamilyRole.owner,
    );
  }

  Family _familyFromRow(Map<dynamic, dynamic> row) {
    return Family(
      id: '${row['id'] ?? ''}',
      name: '${row['name'] ?? ''}',
      inviteCode: '${row['invite_code'] ?? ''}',
      ownerUserId: '${row['owner_user_id'] ?? ''}',
      babyProfileId: '${row['baby_profile_id'] ?? ''}',
    );
  }

  FamilyMember _memberFromRow(Map<dynamic, dynamic> row) {
    final roleRaw = '${row['role'] ?? 'member'}';
    return FamilyMember(
      userId: '${row['user_id'] ?? ''}',
      displayName: '${row['display_name'] ?? ''}',
      role: roleRaw == FamilyRole.owner.name
          ? FamilyRole.owner
          : FamilyRole.member,
    );
  }

  AuthUser _actorForInsert(AuthUser owner, User? sessionUser) {
    final sessionId = sessionUser?.id.trim() ?? '';
    if (sessionId.isEmpty || sessionId == owner.id) return owner;
    return AuthUser(
      id: sessionId,
      email: owner.email,
      displayName: owner.displayName,
    );
  }

  bool _isUniqueViolation(Object error) {
    return error is PostgrestException && error.code == '23505';
  }

  static Exception _mapRemoteError(Object error) {
    if (error is FamilyNotSignedInException ||
        error is FamilyMissingTableException ||
        error is FamilyRlsException ||
        error is FamilyRemoteException ||
        error is FamilyInviteException ||
        error is FamilyAlreadyExistsException ||
        error is FamilyPermissionException ||
        error is AuthNotConfiguredException) {
      return error as Exception;
    }
    if (_isMissingAuth(error)) {
      return const FamilyNotSignedInException();
    }
    if (_isMissingTable(error)) {
      return const FamilyMissingTableException();
    }
    if (_isRls(error)) {
      final remote = FamilyRemoteException.from(error);
      return FamilyRlsException(
        code: remote.code,
        message: remote.message,
        details: remote.details,
      );
    }
    return FamilyRemoteException.from(error);
  }

  static String userFacingMessage(Object error) {
    if (error is FamilyNotSignedInException) return signInFirstMessage;
    if (error is FamilyMissingTableException) {
      return missingFamiliesTableMessage;
    }
    if (_isMissingAuth(error)) return signInFirstMessage;
    if (_isMissingTable(error)) return missingFamiliesTableMessage;

    if (error is FamilyRlsException) {
      return _formatRemote(
        code: error.code,
        message: error.message,
        details: error.details,
        rls: true,
      );
    }
    if (error is FamilyRemoteException) {
      return _formatRemote(
        code: error.code,
        message: error.message,
        details: error.details,
      );
    }
    if (error is PostgrestException) {
      return _formatRemote(
        code: error.code,
        message: error.message,
        details: _joinDetails(error.details, error.hint),
        rls: _isRls(error),
      );
    }
    if (error is AuthException) {
      return _formatRemote(code: error.statusCode, message: error.message);
    }
    return error.toString();
  }

  static String _formatRemote({
    String? code,
    required String message,
    String? details,
    bool rls = false,
  }) {
    final codeText = code?.trim() ?? '';
    final body = [
      message.trim(),
      if (details != null && details.trim().isNotEmpty) details.trim(),
    ].where((part) => part.isNotEmpty).join(' — ');
    if (rls) {
      if (codeText.isNotEmpty && body.isNotEmpty) {
        return 'RLS ($codeText): $body';
      }
      if (body.isNotEmpty) return 'RLS: $body';
      if (codeText.isNotEmpty) return 'RLS ($codeText)';
      return 'RLS';
    }
    if (codeText.isNotEmpty && body.isNotEmpty) return '$codeText: $body';
    if (body.isNotEmpty) return body;
    if (codeText.isNotEmpty) return codeText;
    return 'Erro Supabase';
  }

  static bool _isMissingAuth(Object error) {
    if (error is FamilyNotSignedInException) return true;
    if (error is AuthException) {
      final status = error.statusCode ?? '';
      final text = error.message.toLowerCase();
      if (status == '401' || status == '403') return true;
      if (text.contains('jwt') || text.contains('not authenticated')) {
        return true;
      }
    }
    if (error is PostgrestException) {
      final code = error.code ?? '';
      final text =
          '${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
              .toLowerCase();
      if (code == 'PGRST301' || code == '401') return true;
      if (text.contains('jwt expired') || text.contains('not authenticated')) {
        return true;
      }
    }
    return false;
  }

  static bool _isMissingTable(Object error) {
    if (error is FamilyMissingTableException) return true;
    final code = error is PostgrestException ? (error.code ?? '') : '';
    final text = error is PostgrestException
        ? '${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
              .toLowerCase()
        : error.toString().toLowerCase();
    if (code == '42P01' || code == 'PGRST205') return true;
    if (text.contains('schema cache') && text.contains('table')) return true;
    if (text.contains('does not exist') &&
        (text.contains('families') || text.contains('family_members'))) {
      return true;
    }
    if (text.contains('could not find the table')) return true;
    return false;
  }

  static bool _isRls(Object error) {
    if (error is FamilyRlsException) return true;
    final code = error is PostgrestException ? (error.code ?? '') : '';
    final text = error is PostgrestException
        ? '${error.message} ${error.details ?? ''} ${error.hint ?? ''}'
              .toLowerCase()
        : error.toString().toLowerCase();
    if (code == '42501') return true;
    if (text.contains('row-level security') ||
        text.contains('row level security')) {
      return true;
    }
    if (text.contains('violates row-level security')) return true;
    return false;
  }
}
