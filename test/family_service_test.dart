import 'dart:math';

import 'package:cerebro/models/family.dart';
import 'package:cerebro/services/auth_service.dart';
import 'package:cerebro/services/family_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FamilyCache adapter typeId is 18', () {
    expect(FamilyCacheAdapter().typeId, 18);
  });

  test('generated invite code is 8 uppercase alphanumeric', () {
    final code = FamilyService.generateInviteCode(Random(0));
    expect(code.length, 8);
    expect(code, equals(code.toUpperCase()));
    expect(RegExp(r'^[A-Z0-9]{8}$').hasMatch(code), isTrue);
    expect(FamilyService.isValidInviteCode(code), isTrue);
  });

  test('invite codes of length 6-8 are valid', () {
    expect(FamilyService.isValidInviteCode('ABC123'), isTrue);
    expect(FamilyService.isValidInviteCode('ABCD12'), isTrue);
    expect(FamilyService.isValidInviteCode('ABCD123'), isTrue);
    expect(FamilyService.isValidInviteCode('ABCD1234'), isTrue);
    expect(FamilyService.isValidInviteCode('abc123'), isTrue);
    expect(FamilyService.isValidInviteCode('AB12'), isFalse);
    expect(FamilyService.isValidInviteCode('ABCDE'), isFalse);
    expect(FamilyService.isValidInviteCode('ABCD12345'), isFalse);
    expect(FamilyService.isValidInviteCode(''), isFalse);
    expect(FamilyService.isValidInviteCode('ABC-123'), isFalse);
  });

  test('owner cannot be removed', () {
    expect(
      FamilyService.canRemoveMember(
        actorUserId: 'owner',
        ownerUserId: 'owner',
        targetUserId: 'owner',
      ),
      isFalse,
    );
    expect(
      FamilyService.canRemoveMember(
        actorUserId: 'member',
        ownerUserId: 'owner',
        targetUserId: 'other',
      ),
      isFalse,
    );
    expect(
      FamilyService.canRemoveMember(
        actorUserId: 'owner',
        ownerUserId: 'owner',
        targetUserId: 'member',
      ),
      isTrue,
    );
  });

  test('createFamily works locally without network', () async {
    final service = FamilyService(random: Random(1));
    const owner = AuthUser(id: 'u1', email: 'a@b.com', displayName: 'Ana');
    final family = await service.createFamily(owner, 'current');

    expect(family.ownerUserId, 'u1');
    expect(family.babyProfileId, 'current');
    expect(family.name, 'Ana');
    expect(family.inviteCode.length, inInclusiveRange(6, 8));
    expect(FamilyService.isValidInviteCode(family.inviteCode), isTrue);
    expect(service.cachedMembers, hasLength(1));
    expect(service.cachedMembers.single.role, FamilyRole.owner);
    expect(service.cachedMembers.single.userId, 'u1');
  });

  test('createFamily requires a signed-in user', () async {
    final service = FamilyService(random: Random(4));
    const owner = AuthUser(id: '', email: 'a@b.com', displayName: 'Ana');
    await expectLater(
      service.createFamily(owner, 'current'),
      throwsA(isA<FamilyNotSignedInException>()),
    );
    expect(
      FamilyService.userFacingMessage(const FamilyNotSignedInException()),
      'Inicie sessão primeiro',
    );
  });

  test('userFacingMessage shows real Postgrest code, missing table, and RLS', () {
    expect(
      FamilyService.userFacingMessage(const FamilyMissingTableException()),
      'Tabela families em falta no Supabase',
    );
    expect(
      FamilyService.userFacingMessage(
        PostgrestException(
          message: 'relation "public.families" does not exist',
          code: '42P01',
        ),
      ),
      'Tabela families em falta no Supabase',
    );
    expect(
      FamilyService.userFacingMessage(
        PostgrestException(
          message:
              'Could not find the table \'public.families\' in the schema cache',
          code: 'PGRST205',
        ),
      ),
      'Tabela families em falta no Supabase',
    );
    expect(
      FamilyService.userFacingMessage(
        PostgrestException(
          message:
              'new row violates row-level security policy for table "families"',
          code: '42501',
        ),
      ),
      'RLS (42501): new row violates row-level security policy for table "families"',
    );
    expect(
      FamilyService.userFacingMessage(
        PostgrestException(
          message: 'JSON object requested, multiple (or no) rows returned',
          code: 'PGRST116',
        ),
      ),
      'PGRST116: JSON object requested, multiple (or no) rows returned',
    );
  });

  test('joinWithCode without a client stays offline', () async {
    final service = FamilyService(random: Random(3));
    const user = AuthUser(id: 'u2', email: 'b@b.com', displayName: 'B');
    await expectLater(
      service.joinWithCode('ABCD1234', user: user),
      throwsA(isA<AuthNotConfiguredException>()),
    );
    expect(service.cachedFamily, isNull);
  });

  test('removeMember helper blocks removing the owner', () async {
    final service = FamilyService(random: Random(2));
    const owner = AuthUser(id: 'owner', email: 'o@b.com', displayName: 'O');
    await service.createFamily(owner, 'baby');

    await expectLater(
      service.removeMember('owner', actor: owner),
      throwsA(isA<FamilyPermissionException>()),
    );
  });
}
