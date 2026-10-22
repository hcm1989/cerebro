import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;

import '../models/family.dart';
import '../services/family_service.dart';
import '../services/hive_service.dart';
import 'auth_provider.dart';
import 'baby_profile_provider.dart';

class FamilySnapshot {
  const FamilySnapshot({
    this.family,
    this.members = const [],
  });

  final Family? family;
  final List<FamilyMember> members;

  bool get hasFamily => family != null;

  bool isOwner(String? userId) {
    return userId != null &&
        family != null &&
        family!.ownerUserId == userId;
  }
}

final familyServiceProvider = Provider<FamilyService>((ref) {
  return FamilyService(currentUser: () => ref.read(authSessionProvider));
});

class FamilyNotifier extends Notifier<FamilySnapshot> {
  FamilyService get _service => ref.read(familyServiceProvider);

  int _loadEpoch = 0;

  void _invalidateLoads() => _loadEpoch++;

  @override
  FamilySnapshot build() {
    ref.listen(authSessionProvider, (previous, next) {
      if (previous?.id == next?.id) return;
      Future.microtask(refresh);
    });
    return FamilySnapshot(
      family: _service.cachedFamily,
      members: _service.cachedMembers,
    );
  }

  Future<void> refresh() async {
    final epoch = ++_loadEpoch;
    final user = ref.read(authSessionProvider);
    Family? family;
    try {
      family = await _service.loadCurrentFamily(user: user);
    } catch (_) {
      family = _service.cachedFamily;
    }
    if (epoch != _loadEpoch) return;
    if (family == null) {
      state = const FamilySnapshot();
      return;
    }
    var members = const <FamilyMember>[];
    try {
      members = await _service.listMembers(familyId: family.id);
    } catch (_) {
      members = _service.cachedMembers;
    }
    if (epoch != _loadEpoch) return;
    state = FamilySnapshot(family: family, members: members);
  }

  Future<Family> createFamily({String? name}) async {
    _invalidateLoads();
    final user = ref.read(authSessionProvider);
    if (user == null) throw const FamilyNotSignedInException();
    final babyId =
        ref.read(babyProfileProvider)?.id ?? HiveService.currentBabyProfileKey;
    final family = await _service.createFamily(user, babyId, name: name);
    var members = _service.cachedMembers;
    try {
      members = await _service.listMembers(familyId: family.id);
    } catch (_) {
      members = _service.cachedMembers;
    }
    state = FamilySnapshot(family: family, members: members);
    return family;
  }

  Future<Family> joinWithCode(String code) async {
    _invalidateLoads();
    final user = ref.read(authSessionProvider);
    if (user == null) throw const FamilyNotSignedInException();
    final family = await _service.joinWithCode(code, user: user);
    var members = _service.cachedMembers;
    try {
      members = await _service.listMembers(familyId: family.id);
    } catch (_) {
      members = _service.cachedMembers;
    }
    state = FamilySnapshot(family: family, members: members);
    return family;
  }

  Future<void> leaveFamily() async {
    _invalidateLoads();
    final user = ref.read(authSessionProvider);
    await _service.leaveFamily(actor: user);
    state = const FamilySnapshot();
  }

  Future<void> removeMember(String userId) async {
    final user = ref.read(authSessionProvider);
    await _service.removeMember(userId, actor: user);
    final family = state.family;
    if (family == null) return;
    var members = state.members.where((m) => m.userId != userId).toList();
    try {
      members = await _service.listMembers(familyId: family.id);
    } catch (_) {}
    state = FamilySnapshot(family: family, members: members);
  }
}

final familyProvider = NotifierProvider<FamilyNotifier, FamilySnapshot>(
  FamilyNotifier.new,
);
