import 'dart:convert';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/cache_storage.dart';
import '../domain/events_repository.dart';
import '../domain/models/check_in_result.dart';
import '../domain/models/event_post.dart';
import '../domain/models/registration.dart';
import 'models/check_in_result_model.dart';
import 'models/event_post_model.dart';
import 'models/registration_model.dart';

class EventsRepositoryImpl implements EventsRepository {
  final ApiClient _api = ApiClient.instance;
  final CacheStorage _cache = CacheStorage.instance;

  String _listCacheKey(String? categoryId) =>
      'events_list_${categoryId ?? 'all'}_1';

  List<EventPost> _mapList(List<dynamic> data) => data
      .whereType<Map<String, dynamic>>()
      .map((e) => EventPostModel.fromJson(e).toDomain())
      .toList();

  @override
  Future<List<EventPost>> getEventsList({
    int page = 1,
    int limit = 20,
    String? categoryId,
  }) async {
    final data = await _api.get(
      ApiEndpoints.eventsList,
      params: categoryId != null ? {'category': categoryId} : null,
    );
    if (data is! List) {
      throw const ServerException('Некорректный ответ списка событий.');
    }
    await _cache.putWithExpiry(
      _listCacheKey(categoryId),
      jsonEncode(data),
      const Duration(minutes: 15),
    );
    return _mapList(data);
  }

  @override
  Future<List<EventPost>?> getCachedEventsList({String? categoryId}) async {
    final raw = await _cache.getIfFresh(_listCacheKey(categoryId));
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      if (data is List) return _mapList(data);
    } catch (_) {
      // битый кэш.
    }
    return null;
  }

  @override
  Future<EventPost> getEventById(String id) async {
    final data = await _api.get(ApiEndpoints.eventDetail(id));
    if (data is Map<String, dynamic>) {
      return EventPostModel.fromJson(data).toDomain();
    }
    throw const NotFoundException('Событие не найдено.');
  }

  @override
  Future<void> registerForEvent(String id) =>
      _api.post(ApiEndpoints.eventRegister(id));

  @override
  Future<void> cancelRegistration(String id) =>
      _api.delete(ApiEndpoints.eventRegister(id));

  @override
  Future<String> getTicket(String id) async {
    final data = await _api.get(ApiEndpoints.eventTicket(id));
    if (data is Map && data['ticketUuid'] != null) {
      return data['ticketUuid'].toString();
    }
    throw const NotFoundException('Билет не найден.');
  }

  @override
  Future<void> addToFavorites(String id) =>
      _api.post(ApiEndpoints.favoriteAdd(id));

  @override
  Future<void> removeFromFavorites(String id) =>
      _api.delete(ApiEndpoints.favoriteRemove(id));

  @override
  Future<List<EventPost>> getFavorites() async {
    final data = await _api.get(ApiEndpoints.favoritesList);
    if (data is List) {
      // Эндпоинт отдаёт сами события без isFavorited — раз они в избранном,
      // принудительно помечаем true. (img приходит относительным, поэтому
      // в профиле картинку у избранного не показываем.)
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => EventPostModel.fromJson(e).toDomain().copyWith(
                isFavorited: true,
              ))
          .toList();
    }
    return const [];
  }

  @override
  Future<CheckInResult> checkIn(String ticketUuid) async {
    final data = await _api.post(
      ApiEndpoints.checkIn,
      data: {'ticketUuid': ticketUuid},
    );
    if (data is Map<String, dynamic>) {
      return CheckInResultModel.fromJson(data).toDomain();
    }
    throw const ServerException('Некорректный ответ проверки билета.');
  }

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
}
