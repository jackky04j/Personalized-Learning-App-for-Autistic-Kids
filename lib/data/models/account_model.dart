// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

/// Supervisor roles defined in Technical Paper Section IV.A.
enum UserRole {
  parent('parent', 'Parent'),
  caregiver('caregiver', 'Caregiver'),
  educator('educator', 'Educator');

  const UserRole(this.key, this.label);
  final String key;
  final String label;

  static UserRole fromKey(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.key == raw,
      orElse: () => UserRole.parent,
    );
  }
}

/// Guardian/Educator account stored in local SQLite and mirrored to Firestore.
class AccountModel {
  const AccountModel({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
    this.activeChildId,
    this.passwordHash,
    this.passwordSalt,
    this.isGuest = false,
  });

  final String uid;
  final String displayName;
  final String email;
  final UserRole role;
  final String? activeChildId;
  final String? passwordHash;
  final String? passwordSalt;
  final bool isGuest;
  final DateTime createdAt;
  final DateTime updatedAt;

  AccountModel copyWith({
    String? displayName,
    UserRole? role,
    String? activeChildId,
    bool clearActiveChild = false,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      role: role ?? this.role,
      activeChildId:
          clearActiveChild ? null : (activeChildId ?? this.activeChildId),
      passwordHash: passwordHash,
      passwordSalt: passwordSalt,
      isGuest: isGuest,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'uid': uid,
        'display_name': displayName,
        'email': email.toLowerCase(),
        'role': role.key,
        'active_child_id': activeChildId,
        'password_hash': passwordHash,
        'password_salt': passwordSalt,
        'is_guest': isGuest ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory AccountModel.fromSqlMap(Map<String, Object?> map) {
    return AccountModel(
      uid: map['uid'] as String,
      displayName: map['display_name'] as String? ?? 'Guardian',
      email: map['email'] as String? ?? '',
      role: UserRole.fromKey(map['role'] as String?),
      activeChildId: map['active_child_id'] as String?,
      passwordHash: map['password_hash'] as String?,
      passwordSalt: map['password_salt'] as String?,
      isGuest: (map['is_guest'] as int? ?? 0) == 1,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'uid': uid,
        'displayName': displayName,
        'email': email,
        'role': role.key,
        'activeChildId': activeChildId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
