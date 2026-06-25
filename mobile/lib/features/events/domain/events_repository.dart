import 'models/check_in_result.dart';
import 'models/event_post.dart';
import 'models/registration.dart';

abstract class EventsRepository {
  /// Сетевой запрос списка событий (+ запись в кэш). Бэкенд не пагинирует.
  Future<List<EventPost>> getEventsList({
    int page,
    int limit,
    String? categoryId,
  });

  /// Чтение списка из кэша (или null).
  Future<List<EventPost>?> getCachedEventsList({String? categoryId});

  Future<EventPost> getEventById(String id);

  Future<void> registerForEvent(String id);

  Future<void> cancelRegistration(String id);

  /// Возвращает ticketUuid.
  Future<String> getTicket(String id);

  Future<void> addToFavorites(String id);

  Future<void> removeFromFavorites(String id);

  Future<List<Registration>> getMyRegistrations();

  /// Избранные события текущего пользователя (GET /api/favorites).
  Future<List<EventPost>> getFavorites();

  /// Проверка билета по QR (POST /api/events/check-in). Для SECURITY/MOD/ADMIN.
  Future<CheckInResult> checkIn(String ticketUuid);
}
