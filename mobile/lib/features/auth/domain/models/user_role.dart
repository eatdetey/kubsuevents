import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Роли пользователя. Значения и иерархия синхронизированы с
/// server/constants/roles.js (ROLES + ROLE_HIERARCHY).
enum UserRole { user, security, editor, mod, admin }

extension UserRoleX on UserRole {
  /// Строка, как её отдаёт/ожидает бэкенд (UPPERCASE).
  String get apiValue {
    switch (this) {
      case UserRole.user:
        return 'USER';
      case UserRole.security:
        return 'SECURITY';
      case UserRole.editor:
        return 'EDITOR';
      case UserRole.mod:
        return 'MOD';
      case UserRole.admin:
        return 'ADMIN';
    }
  }

  /// Человекочитаемое название (русский).
  String get displayName {
    switch (this) {
      case UserRole.user:
        return 'Пользователь';
      case UserRole.security:
        return 'Охрана';
      case UserRole.editor:
        return 'Редактор';
      case UserRole.mod:
        return 'Модератор';
      case UserRole.admin:
        return 'Администратор';
    }
  }

  Color get badgeBackground {
    switch (this) {
      case UserRole.user:
        return AppColors.roleUserBackground;
      case UserRole.security:
        return AppColors.roleSecurityBackground;
      case UserRole.editor:
        return AppColors.roleEditorBackground;
      case UserRole.mod:
        return AppColors.roleModBackground;
      case UserRole.admin:
        return AppColors.roleAdminBackground;
    }
  }

  Color get badgeTextColor {
    switch (this) {
      case UserRole.user:
        return AppColors.roleUserText;
      case UserRole.security:
        return AppColors.roleSecurityText;
      case UserRole.editor:
        return AppColors.roleEditorText;
      case UserRole.mod:
        return AppColors.roleModText;
      case UserRole.admin:
        return AppColors.roleAdminText;
    }
  }

  /// 0 (user) … 4 (admin).
  int get hierarchyLevel {
    switch (this) {
      case UserRole.user:
        return 0;
      case UserRole.security:
        return 1;
      case UserRole.editor:
        return 2;
      case UserRole.mod:
        return 3;
      case UserRole.admin:
        return 4;
    }
  }

  bool isAtLeast(UserRole other) => hierarchyLevel >= other.hierarchyLevel;

  /// Безопасный разбор строки роли (UPPERCASE с бэкенда). Неизвестное → user.
  static UserRole fromString(String value) {
    switch (value.trim().toUpperCase()) {
      case 'SECURITY':
        return UserRole.security;
      case 'EDITOR':
        return UserRole.editor;
      case 'MOD':
        return UserRole.mod;
      case 'ADMIN':
        return UserRole.admin;
      case 'USER':
      default:
        return UserRole.user;
    }
  }
}
