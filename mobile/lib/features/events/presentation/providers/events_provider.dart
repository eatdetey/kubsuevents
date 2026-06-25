import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/events_repository.dart';
import '../../domain/models/event_post.dart';

class EventsProvider extends ChangeNotifier {
  EventsProvider(this._repository);

  final EventsRepository _repository;

  // --- Состояние списка ------------------------------------------------------
  List<EventPost> _eventsList = [];
  List<EventPost> get eventsList => _eventsList;

  bool isLoadingList = false;
  bool isRefreshing = false;
  bool isLoadingMore = false;
  bool hasMore = false; // бэкенд отдаёт все события разом
  String? _currentCategory;
  String? get currentCategory => _currentCategory;
  String? error;

  // --- Детали ----------------------------------------------------------------
  final Map<String, EventPost> _detailCache = {};
  EventPost? getDetail(String id) => _detailCache[id];
  bool isLoadingDetail = false;
  String? detailError;

  final StreamController<String> _snackbarController =
      StreamController<String>.broadcast();
  Stream<String> get onError => _snackbarController.stream;

  @override
  void dispose() {
    _snackbarController.close();
    super.dispose();
  }

  // --- Список ----------------------------------------------------------------

  Future<void> loadEvents({String? categoryId, bool refresh = false}) async {
    _currentCategory = categoryId;

    if (refresh) {
      isRefreshing = true;
      notifyListeners();
      await _fetchList(categoryId);
      return;
    }

    final cached = await _repository.getCachedEventsList(categoryId: categoryId);
    if (cached != null && cached.isNotEmpty) {
      _eventsList = cached;
      isLoadingList = false;
      error = null;
      notifyListeners();
      unawaited(_refreshFromNetwork(categoryId));
      return;
    }

    isLoadingList = true;
    error = null;
    notifyListeners();
    await _fetchList(categoryId);
  }

  Future<void> _fetchList(String? categoryId) async {
    try {
      _eventsList = await _repository.getEventsList(categoryId: categoryId);
      hasMore = false;
      error = null;
    } on AppException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Неизвестная ошибка';
    } finally {
      isLoadingList = false;
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> _refreshFromNetwork(String? categoryId) async {
    try {
      _eventsList = await _repository.getEventsList(categoryId: categoryId);
      hasMore = false;
      notifyListeners();
    } catch (_) {
      // тихо.
    }
  }

  Future<void> loadMore() async {}

  // --- Детали ----------------------------------------------------------------

  Future<void> loadEventDetail(String id) async {
    if (_detailCache.containsKey(id)) return;
    isLoadingDetail = true;
    detailError = null;
    notifyListeners();
    try {
      _detailCache[id] = await _repository.getEventById(id);
      detailError = null;
    } on AppException catch (e) {
      detailError = e.message;
    } catch (_) {
      detailError = 'Неизвестная ошибка';
    } finally {
      isLoadingDetail = false;
      notifyListeners();
    }
  }

  // --- Избранное (оптимистично) ---------------------------------------------

  Future<void> toggleFavorite(String id) async {
    final base = _find(id);
    if (base == null) return;
    final bool wasFavorited = base.isFavorited;

    _apply(id, (e) => e.copyWith(isFavorited: !wasFavorited));
    notifyListeners();

    try {
      if (wasFavorited) {
        await _repository.removeFromFavorites(id);
      } else {
        await _repository.addToFavorites(id);
      }
    } catch (e) {
      _apply(id, (event) => event.copyWith(isFavorited: wasFavorited));
      notifyListeners();
      _emit(e, 'Не удалось изменить избранное');
    }
  }

  // --- Регистрация (оптимистично) -------------------------------------------

  Future<void> toggleRegistration(String id) async {
    final base = _find(id);
    if (base == null) return;
    final bool wasRegistered = base.isRegistered;
    final int prevCount = base.registrationsCount;
    final int newCount = wasRegistered
        ? (prevCount - 1).clamp(0, 1 << 30)
        : prevCount + 1;

    _apply(
      id,
      (e) => e.copyWith(
        isRegistered: !wasRegistered,
        registrationsCount: newCount,
      ),
    );
    notifyListeners();

    try {
      if (wasRegistered) {
        await _repository.cancelRegistration(id);
      } else {
        await _repository.registerForEvent(id);
      }
    } catch (e) {
      _apply(
        id,
        (event) => event.copyWith(
          isRegistered: wasRegistered,
          registrationsCount: prevCount,
        ),
      );
      notifyListeners();
      _emit(e, 'Не удалось изменить регистрацию');
    }
  }

  // --- helpers ---------------------------------------------------------------

  EventPost? _find(String id) {
    final i = _eventsList.indexWhere((e) => e.id == id);
    if (i != -1) return _eventsList[i];
    return _detailCache[id];
  }

  /// Применяет преобразование к событию и в списке, и в кэше деталей.
  void _apply(String id, EventPost Function(EventPost) transform) {
    final i = _eventsList.indexWhere((e) => e.id == id);
    if (i != -1) _eventsList[i] = transform(_eventsList[i]);
    final d = _detailCache[id];
    if (d != null) _detailCache[id] = transform(d);
  }

  void _emit(Object e, String fallback) {
    _snackbarController.add(e is AppException ? e.message : fallback);
  }
}
