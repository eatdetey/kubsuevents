import 'package:flutter/foundation.dart';

/// Доменная модель новости.
///
/// Особенности реального API (server/controllers/newspostController.js):
///   * текст приходит в поле `description` → здесь это [content];
///   * у новостей НЕТ изображения → [imageUrl] всегда null (плейсхолдер article);
///   * [likesCount]/[isLiked]/[commentsCount] не приходят в списке —
///     догружаются на экране деталей (/likes/count, /comments).
@immutable
class NewsPost {
  const NewsPost({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.authorName,
    required this.createdAt,
    required this.likesCount,
    required this.isLiked,
    required this.commentsCount,
    required this.categories,
  });

  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final String authorName;
  final DateTime createdAt;
  final int likesCount;
  final bool isLiked;
  final int commentsCount;
  final List<String> categories;

  NewsPost copyWith({
    int? likesCount,
    bool? isLiked,
    int? commentsCount,
  }) {
    return NewsPost(
      id: id,
      title: title,
      content: content,
      imageUrl: imageUrl,
      authorName: authorName,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      commentsCount: commentsCount ?? this.commentsCount,
      categories: categories,
    );
  }
}
