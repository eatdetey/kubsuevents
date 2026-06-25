import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/comment.dart';
import '../../domain/models/news_post.dart';
import '../../domain/news_repository.dart';

class NewsProvider extends ChangeNotifier {
  NewsProvider(this._repository);

  final NewsRepository _repository;

  // --- Состояние списка ------------------------------------------------------
  List<NewsPost> _newsList = [];
  List<NewsPost> get newsList => _newsList;

  bool isLoadingList = false;
  bool isRefreshing = false;
  bool isLoadingMore = false;
  bool hasMore = false; // бэкенд отдаёт все новости разом
  String? _currentCategory;
  String? get currentCategory => _currentCategory;
  String? error;

  // --- Состояние деталей -----------------------------------------------------
  final Map<String, NewsPost> _detailCache = {};
  NewsPost? getDetail(String id) => _detailCache[id];
  bool isLoadingDetail = false;
  String? detailError;

  // Ошибки негруппового действия (например, неудачный лайк), которые экраны
  // показывают как SnackBar (RULE 3).
  final StreamController<String> _snackbarController =
      StreamController<String>.broadcast();
  Stream<String> get onError => _snackbarController.stream;

  @override
  void dispose() {
    _snackbarController.close();
    super.dispose();
  }

  // --- Список ----------------------------------------------------------------

  Future<void> loadNews({String? categoryId, bool refresh = false}) async {
    _currentCategory = categoryId;

    if (refresh) {
      isRefreshing = true;
      notifyListeners();
      await _fetchList(categoryId);
      return;
    }

    // Показать кэш мгновенно, затем тихо обновить (RULE 4/5).
    final cached = await _repository.getCachedNewsList(categoryId: categoryId);
    if (cached != null && cached.isNotEmpty) {
      _newsList = cached;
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
      _newsList = await _repository.getNewsList(categoryId: categoryId);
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

  /// Фоновое обновление поверх показанного кэша — без индикаторов.
  Future<void> _refreshFromNetwork(String? categoryId) async {
    try {
      _newsList = await _repository.getNewsList(categoryId: categoryId);
      hasMore = false;
      notifyListeners();
    } catch (_) {
      // тихо: кэш уже показан.
    }
  }

  /// Бэкенд не пагинирует новости — подгрузки нет.
  Future<void> loadMore() async {}

  // --- Детали ----------------------------------------------------------------

  Future<void> loadNewsDetail(String id) async {
    if (_detailCache.containsKey(id)) return;
    isLoadingDetail = true;
    detailError = null;
    notifyListeners();
    try {
      final post = await _repository.getNewsById(id);
      // Догружаем точные счётчики лайков и личный признак.
      NewsPost enriched = post;
      try {
        final info = await _repository.getLikesInfo(id);
        enriched = post.copyWith(
          likesCount: info.likesCount,
          isLiked: info.isLiked,
        );
      } catch (_) {
        // лайки не критичны для показа новости.
      }
      _detailCache[id] = enriched;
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

  // --- Лайк (оптимистично) ---------------------------------------------------

  Future<void> toggleLike(String id) async {
    final listIndex = _newsList.indexWhere((p) => p.id == id);
    final detail = _detailCache[id];

    // Базовое состояние для отката.
    final NewsPost? base =
        listIndex != -1 ? _newsList[listIndex] : detail;
    if (base == null) return;

    final bool wasLiked = base.isLiked;
    final int prevCount = base.likesCount;
    final int newCount =
        wasLiked ? (prevCount - 1).clamp(0, 1 << 30) : prevCount + 1;

    void apply({required bool liked, required int count}) {
      if (listIndex != -1) {
        _newsList[listIndex] =
            _newsList[listIndex].copyWith(isLiked: liked, likesCount: count);
      }
      final d = _detailCache[id];
      if (d != null) {
        _detailCache[id] = d.copyWith(isLiked: liked, likesCount: count);
      }
    }

    // Оптимистично.
    apply(liked: !wasLiked, count: newCount);
    notifyListeners();

    try {
      if (wasLiked) {
        await _repository.unlikeNews(id);
      } else {
        await _repository.likeNews(id);
      }
    } catch (e) {
      // Откат.
      apply(liked: wasLiked, count: prevCount);
      notifyListeners();
      _snackbarController.add(
        e is AppException ? e.message : 'Не удалось изменить лайк',
      );
    }
  }

  // --- Комментарии (делегирование репозиторию, бросают при ошибке) ----------

  Future<CommentPage> fetchComments(String newsId, {int page = 1}) =>
      _repository.getComments(newsId, page: page);

  Future<Comment> addComment(String newsId, String content) =>
      _repository.addComment(newsId, content);
}
