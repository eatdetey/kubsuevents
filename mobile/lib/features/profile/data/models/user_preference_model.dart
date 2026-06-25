import '../../domain/models/user_preference.dart';

/// Маппинг категории { id, name, slug } в [UserPreference].
class UserPreferenceModel {
  const UserPreferenceModel(this._json);

  final Map<String, dynamic> _json;

  factory UserPreferenceModel.fromJson(Map<String, dynamic> json) =>
      UserPreferenceModel(json);

  UserPreference toDomain() {
    return UserPreference(
      categoryId: '${_json['id'] ?? ''}',
      categoryName: (_json['name'] ?? '').toString(),
      categorySlug: (_json['slug'] ?? '').toString(),
    );
  }
}
