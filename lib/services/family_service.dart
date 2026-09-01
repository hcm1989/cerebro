import 'dart:math';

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
  String toString() => 'Sign in to manage a family.';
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

class FamilyService {
  FamilyService({
    SupabaseClient? client,
    Box<FamilyCache>? familyBox,
    Box<dynamic>? settingsBox,
    AuthUser? Function()? currentUser,
    Random? random,
  })  : _clientOverride = client,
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
    if (!SupabaseConfig.isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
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

  Future<Family> createFamily(
    AuthUser owner,
    String babyProfileId, {
    String? name,
  }) async {
    final existing = await loadCurrentFamily(user: owner);
    if (existing != null) return existing;

    final familyName = _familyName(owner, name);
    final babyId = babyProfileId.trim().isEmpty
        ? HiveService.currentBabyProfileKey
        : babyProfileId.trim();
    final client = _client;

    Family family;
    if (client != null) {
      family = await _insertRemoteFamily(
        client: client,
        owner: owner,
        name: familyName,
        babyProfileId: babyId,
      );
    } else {
      family = Family(
        id: _uuid.v4(),
        name: familyName,
        inviteCode: generateInviteCode(_rng),
        ownerUserId: owner.id,
        babyProfileId: babyId,
      );
    }

    _members = [_ownerMember(owner)];
    _writeCache(family);
    return family;
  }

  Future<Family> joinWithCode(String code, {AuthUser? user}) async {
    final actor = user ?? _signedInUser;
    if (actor == null) throw const FamilyNotSignedInException();
    if (!isValidInviteCode(code)) throw const FamilyInviteException();

    final normalized = normalizeInviteCode(code);
    final existing = await loadCurrentFamily(user: actor);
    if (existing != null) {
      if (existing.inviteCode == normalized) return existing;
      throw const FamilyAlreadyExistsException();
    }

    final client = _client;
    if (client == null) throw const AuthNotConfiguredException();

    final row = await client
        .from('families')
        .select()
        .eq('invite_code', normalized)
        .maybeSingle();
    if (row == null) throw const FamilyInviteException();

    final family = _familyFromRow(row);
    try {
      await client.from('family_members').insert({
        'family_id': family.id,
        'user_id': actor.id,
        'display_name': _labelFor(actor),
        'role': FamilyRole.member.name,
      });
    } catch (error) {
      if (!_isUniqueViolation(error)) rethrow;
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

    final rows =
        await client.from('family_members').select().eq('family_id', id);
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

    final familyRow =
        await client.from('families').select().eq('id', familyId).maybeSingle();
    if (familyRow == null) return cachedFamily;

    final family = _familyFromRow(familyRow);
    _writeCache(family);
    return family;
  }

  Future<Family> _insertRemoteFamily({
    required SupabaseClient client,
    required AuthUser owner,
    required String name,
    required String babyProfileId,
  }) async {
    Object? lastError;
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
        await client.from('family_members').insert({
          'family_id': family.id,
          'user_id': owner.id,
          'display_name': _labelFor(owner),
          'role': FamilyRole.owner.name,
        });
        return family;
      } catch (error) {
        lastError = error;
        if (!_isUniqueViolation(error)) rethrow;
      }
    }
    throw lastError ?? const FamilyInviteException();
  }

  void _writeCache(Family family) {
    _family = family;
    _familyBox?.put(HiveService.currentFamilyKey, family.toCache());
    _settingsBox?.put(HiveService.familyIdKey, family.id);
    _settingsBox?.put(HiveService.inviteCodeKey, family.inviteCode);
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

  bool _isUniqueViolation(Object error) {
    return error is PostgrestException && error.code == '23505';
  }
}
