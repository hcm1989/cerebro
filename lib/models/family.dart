import 'package:hive/hive.dart';

enum FamilyRole { owner, member }

/// One family that shares a single baby profile.
class Family {
  const Family({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.ownerUserId,
    required this.babyProfileId,
  });

  final String id;
  final String name;
  final String inviteCode;
  final String ownerUserId;
  final String babyProfileId;

  Family copyWith({
    String? id,
    String? name,
    String? inviteCode,
    String? ownerUserId,
    String? babyProfileId,
  }) {
    return Family(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      babyProfileId: babyProfileId ?? this.babyProfileId,
    );
  }

  FamilyCache toCache() {
    return FamilyCache(
      id: id,
      name: name,
      inviteCode: inviteCode,
      ownerUserId: ownerUserId,
      babyProfileId: babyProfileId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Family &&
            id == other.id &&
            name == other.name &&
            inviteCode == other.inviteCode &&
            ownerUserId == other.ownerUserId &&
            babyProfileId == other.babyProfileId;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        inviteCode,
        ownerUserId,
        babyProfileId,
      );
}

class FamilyMember {
  const FamilyMember({
    required this.userId,
    required this.displayName,
    required this.role,
  });

  final String userId;
  final String displayName;
  final FamilyRole role;

  bool get isOwner => role == FamilyRole.owner;

  FamilyMember copyWith({
    String? userId,
    String? displayName,
    FamilyRole? role,
  }) {
    return FamilyMember(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FamilyMember &&
            userId == other.userId &&
            displayName == other.displayName &&
            role == other.role;
  }

  @override
  int get hashCode => Object.hash(userId, displayName, role);
}

/// Hive cache of the current family. typeId 18, box `families`.
class FamilyCache {
  const FamilyCache({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.ownerUserId,
    required this.babyProfileId,
  });

  final String id;
  final String name;
  final String inviteCode;
  final String ownerUserId;
  final String babyProfileId;

  factory FamilyCache.fromFamily(Family family) => family.toCache();

  Family toFamily() {
    return Family(
      id: id,
      name: name,
      inviteCode: inviteCode,
      ownerUserId: ownerUserId,
      babyProfileId: babyProfileId,
    );
  }

  FamilyCache copyWith({
    String? id,
    String? name,
    String? inviteCode,
    String? ownerUserId,
    String? babyProfileId,
  }) {
    return FamilyCache(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      babyProfileId: babyProfileId ?? this.babyProfileId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FamilyCache &&
            id == other.id &&
            name == other.name &&
            inviteCode == other.inviteCode &&
            ownerUserId == other.ownerUserId &&
            babyProfileId == other.babyProfileId;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        inviteCode,
        ownerUserId,
        babyProfileId,
      );
}

class FamilyCacheAdapter extends TypeAdapter<FamilyCache> {
  @override
  final int typeId = 18;

  @override
  FamilyCache read(BinaryReader reader) {
    return FamilyCache(
      id: reader.readString(),
      name: reader.readString(),
      inviteCode: reader.readString(),
      ownerUserId: reader.readString(),
      babyProfileId: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, FamilyCache obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.name)
      ..writeString(obj.inviteCode)
      ..writeString(obj.ownerUserId)
      ..writeString(obj.babyProfileId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FamilyCacheAdapter && typeId == other.typeId;
}
