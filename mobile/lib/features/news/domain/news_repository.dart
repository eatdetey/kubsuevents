import 'models/comment.dart';
import 'models/news_post.dart';

/// Счётчик лайков + личный признак (GET /api/news/:id/likes/count).
typedef LikesInfo = ({int likesCount, bool isLiked});

abstract class NewsRepository {
  /// Сетевой запрос списка новостей (+ запись в кэш).
  /// Бэкенд не пагинирует новости — возвращает все сразу.
  Future<List<NewsPost>> getNewsList({
    int page,
    int limit,
    String? categoryId,
  });

  /// Чтение списка из кэша (или null, если кэша нет).
  Future<List<NewsPost>?> getCachedNewsList({String? categoryId});

  Future<NewsPost> getNewsById(String id);

  /// Счётчик лайков и личный признак для новости.
  Future<LikesInfo> getLikesInfo(String id);

  Future<void> likeNews(String id);

  Future<void> unlikeNews(String id);

  Future<CommentPage> getComments(String id, {int page, int limit});

  Future<Comment> addComment(String id, String content);
}
