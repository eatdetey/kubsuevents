import 'package:flutter/foundation.dart';

/// Комментарий к новости.
/// Источник: GET /api/news/:id/comments → data[] = { id, content, createdAt,
/// author: { id, username } }.
@immutable
class Comment {
  const Comment({
    required this.id,
    required this.content,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String content;
  final String authorId;
  final String authorName;
  final DateTime createdAt;
}

/// Страница комментариев с метаданными пагинации.
@immutable
class CommentPage {
  const CommentPage({
    required this.comments,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  final List<Comment> comments;
  final int page;
  final int totalPages;
  final int total;

  bool get hasMore => page < totalPages;
}
