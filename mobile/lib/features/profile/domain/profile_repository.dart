import '../../events/domain/models/registration.dart';
import 'models/favorite_event.dart';
import 'models/user_preference.dart';

abstract class ProfileRepository {
  Future<List<Registration>> getMyRegistrations();

  /// Возвращает ticketUuid события.
  Future<String> getTicket(String eventId);

  Future<List<FavoriteEvent>> getFavorites();

  Future<void> removeFavorite(String eventId);

  Future<List<UserPreference>> getPreferences();

  Future<List<UserPreference>> updatePreferences(List<String> categoryIds);

  /// Все доступные категории (GET /api/categories) — для секции «Интересы».
  Future<List<UserPreference>> getAllCategories();
}
