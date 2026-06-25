import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../events/data/models/registration_model.dart';
import '../../events/domain/models/registration.dart';
import '../domain/models/favorite_event.dart';
import '../domain/models/user_preference.dart';
import '../domain/profile_repository.dart';
import 'models/favorite_event_model.dart';
import 'models/user_preference_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ApiClient _api = ApiClient.instance;

  @override
  Future<List<Registration>> getMyRegistrations() async {
    final data = await _api.get(ApiEndpoints.userRegistrations);
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => RegistrationModel.fromJson(e).toDomain())
          .toList();
    }
    return const [];
  }

  @override
  Future<String> getTicket(String eventId) async {
    final data = await _api.get(ApiEndpoints.eventTicket(eventId));
    if (data is Map && data['ticketUuid'] != null) {
      return data['ticketUuid'].toString();
    }
    throw const NotFoundException('Билет не найден.');
  }

  @override
  Future<List<FavoriteEvent>> getFavorites() async {
    final data = await _api.get(ApiEndpoints.favoritesList);
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => FavoriteEventModel.fromJson(e).toDomain())
          .toList();
    }
    return const [];
  }

  @override
  Future<void> removeFavorite(String eventId) =>
      _api.delete(ApiEndpoints.favoriteRemove(eventId));

  @override
  Future<List<UserPreference>> getPreferences() async {
    final data = await _api.get(ApiEndpoints.userPreferences);
    return _mapPreferences(data);
  }

  @override
  Future<List<UserPreference>> updatePreferences(
      List<String> categoryIds) async {
    // Бэкенд принимает числа или числовые строки; шлём числа, когда можем.
    final ids = categoryIds
        .map((id) => int.tryParse(id) ?? id)
        .toList(growable: false);
    final data = await _api.put(
      ApiEndpoints.userPreferences,
      data: {'categoryIds': ids},
    );
    return _mapPreferences(data);
  }

  @override
  Future<List<UserPreference>> getAllCategories() async {
    final data = await _api.get(ApiEndpoints.categoriesList);
    return _mapPreferences(data);
  }

  List<UserPreference> _mapPreferences(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => UserPreferenceModel.fromJson(e).toDomain())
          .toList();
    }
    return const [];
  }
}
