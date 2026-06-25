import 'package:flutter/foundation.dart';

/// Категория-интерес пользователя (GET /api/users/me/preferences,
/// GET /api/categories) — { id, name, slug }.
@immutable
class UserPreference {
  const UserPreference({
    required this.categoryId,
    required this.categoryName,
    required this.categorySlug,
  });

  final String categoryId;
  final String categoryName;
  final String categorySlug;
}
