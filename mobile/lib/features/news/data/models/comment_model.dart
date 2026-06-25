import '../../domain/models/comment.dart';

/// Маппинг JSON комментария (DTO бэкенда) в доменный [Comment].
class CommentModel {
  const CommentModel(this._json);

  final Map<String, dynamic> _json;

  factory CommentModel.fromJson(Map<String, dynamic> json) =>
      CommentModel(json);

  Comment toDomain() {
    final author = _json['author'];
    final authorName = (author is Map)
        ? (author['username'] ?? 'Пользователь').toString()
        : 'Пользователь';
    final authorId = (author is Map) ? '${author['id'] ?? ''}' : '';

    return Comment(
      id: '${_json['id'] ?? ''}',
      content: (_json['content'] ?? '').toString(),
      authorId: authorId,
      authorName: authorName.isEmpty ? 'Пользователь' : authorName,
      createdAt:
          DateTime.tryParse(_json['createdAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}
