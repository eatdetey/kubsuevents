import 'dart:convert';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/cache_storage.dart';
import '../domain/models/comment.dart';
import '../domain/models/news_post.dart';
import '../domain/news_repository.dart';
import 'models/comment_model.dart';
import 'models/news_post_model.dart';

class NewsRepositoryImpl implements NewsRepository {
  final ApiClient _api = ApiClient.instance;
  final CacheStorage _cache = CacheStorage.instance;

  String _listCacheKey(String? categoryId) =>
      'news_list_${categoryId ?? 'all'}_1';

  List<NewsPost> _mapList(List<dynamic> data) => data
      .whereType<Map<String, dynamic>>()
      .map((e) => NewsPostModel.fromJson(e).toDomain())
      .toList();

  @override
  Future<List<NewsPost>> getNewsList({
    int page = 1,
    int limit = 20,
    String? categoryId,
  }) async {
    final data = await _api.get(
      ApiEndpoints.newsList,
      params: categoryId != null ? {'category': categoryId} : null,
    );
    if (data is! List) {
      throw const ServerException('Некорректный ответ списка новостей.');
    }
    // Кэшируем сырой JSON (RULE 4) с TTL 15 минут — без сериализации домена.
    await _cache.putWithExpiry(
      _listCacheKey(categoryId),
      jsonEncode(data),
      const Duration(minutes: 15),
    );
    return _mapList(data);
  }

  @override
  Future<List<NewsPost>?> getCachedNewsList({String? categoryId}) async {
    final raw = await _cache.getIfFresh(_listCacheKey(categoryId));
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      if (data is List) return _mapList(data);
    } catch (_) {
      // битый кэш — игнорируем.
    }
    return null;
  }

  @override
  Future<NewsPost> getNewsById(String id) async {
    final data = await _api.get(ApiEndpoints.newsDetail(id));
    if (data is Map<String, dynamic>) {
      return NewsPostModel.fromJson(data).toDomain();
    }
    throw const NotFoundException('Новость не найдена.');
  }

  @override
  Future<LikesInfo> getLikesInfo(String id) async {
    final data = await _api.get(ApiEndpoints.newsLikesCount(id));
    if (data is Map) {
      final count = data['likesCount'];
      return (
        likesCount: count is num ? count.toInt() : 0,
        isLiked: data['liked'] == true,
      );
    }
    return (likesCount: 0, isLiked: false);
  }

  @override
  Future<void> likeNews(String id) => _api.post(ApiEndpoints.newsLike(id));

  @override
  Future<void> unlikeNews(String id) => _api.delete(ApiEndpoints.newsLike(id));

  @override
  Future<CommentPage> getComments(String id, {int page = 1, int limit = 20}) async {
    final data = await _api.get(
      ApiEndpoints.newsComments(id),
      params: {'page': page, 'limit': limit},
    );
    if (data is! Map) {
      throw const ServerException('Некорректный ответ комментариев.');
    }
    final rawList = data['data'];
    final comments = (rawList is List)
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => CommentModel.fromJson(e).toDomain())
            .toList()
        : <Comment>[];
    final pagination = data['pagination'];
    final int total = (pagination is Map && pagination['total'] is num)
        ? (pagination['total'] as num).toInt()
        : comments.length;
    final int totalPages = (pagination is Map && pagination['totalPages'] is num)
        ? (pagination['totalPages'] as num).toInt()
        : 1;
    final int currentPage = (pagination is Map && pagination['page'] is num)
        ? (pagination['page'] as num).toInt()
        : page;

    return CommentPage(
      comments: comments,
      page: currentPage,
      totalPages: totalPages,
      total: total,
    );
  }

  @override
  Future<Comment> addComment(String id, String content) async {
    final data = await _api.post(
      ApiEndpoints.newsComments(id),
      data: {'content': content},
    );
    if (data is Map<String, dynamic>) {
      return CommentModel.fromJson(data).toDomain();
    }
    throw const ServerException('Не удалось добавить комментарий.');
  }
}
