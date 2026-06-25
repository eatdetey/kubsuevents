import 'package:flutter/foundation.dart';

import 'user_role.dart';

/// Доменная модель пользователя.
/// Источник: GET /api/user/profile → { id, email, username, role, createdAt }.
@immutable
class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String email;
  final UserRole role;
  final DateTime createdAt;

  factory User.fromJson(Map<String, dynamic> json) {
    final email = (json['email'] ?? '').toString();
    final rawUsername = json['username']?.toString();
    final username = (rawUsername == null || rawUsername.isEmpty)
        ? (email.contains('@') ? email.split('@').first : email)
        : rawUsername;

    return User(
      id: '${json['id'] ?? ''}',
      email: email,
      username: username,
      role: UserRoleX.fromString((json['role'] ?? 'USER').toString()),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}
