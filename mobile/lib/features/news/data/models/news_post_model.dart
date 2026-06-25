import '../../domain/models/news_post.dart';

/// Маппинг сырого JSON новости (с бэкенда) в доменную [NewsPost].
/// Все поля разбираются null-безопасно (RULE 10).
class NewsPostModel {
  const NewsPostModel(this._json);

  final Map<String, dynamic> _json;

  factory NewsPostModel.fromJson(Map<String, dynamic> json) =>
      NewsPostModel(json);

  NewsPost toDomain() {
    return NewsPost(
      id: '${_json['id'] ?? ''}',
      title: (_json['title'] ?? '').toString(),
      // На бэкенде текст новости лежит в `description`.
      content: (_json['description'] ?? '').toString(),
      // У новостей изображения нет.
      imageUrl: null,
      authorName: _parseAuthor(),
      createdAt: _parseDate(),
      likesCount: _asInt(_json['likesCount']),
      isLiked: _json['isLiked'] == true,
      commentsCount: _asInt(_json['commentsCount']),
      categories: _parseCategories(),
    );
  }

  String _parseAuthor() {
    final user = _json['user'];
    if (user is Map) {
      // include возвращает только { id, email } — username недоступен.
      final email = (user['email'] ?? '').toString();
      if (email.isNotEmpty) return email;
    }
    return 'КубГУ';
  }

  DateTime _parseDate() {
    final raw = (_json['createdAt'] ?? _json['last_updated'] ?? '').toString();
    return DateTime.tryParse(raw) ?? DateTime.now();
  }

  List<String> _parseCategories() {
    // Ключ `categories` (lowercase) — так Sequelize отдаёт belongsToMany.
    final raw = _json['categories'] ?? _json['Categories'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((c) => (c['name'] ?? '').toString())
          .where((name) => name.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
