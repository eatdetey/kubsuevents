import '../../domain/models/favorite_event.dart';

/// Маппинг элемента GET /api/favorites в [FavoriteEvent].
/// Каждый элемент — само событие: { id, title, starts, place, ... }.
class FavoriteEventModel {
  const FavoriteEventModel(this._json);

  final Map<String, dynamic> _json;

  factory FavoriteEventModel.fromJson(Map<String, dynamic> json) =>
      FavoriteEventModel(json);

  FavoriteEvent toDomain() {
    final id = '${_json['id'] ?? ''}';
    return FavoriteEvent(
      id: id,
      eventId: id,
      eventTitle: (_json['title'] ?? '').toString(),
      eventDate:
          DateTime.tryParse(_json['starts']?.toString() ?? '') ??
              DateTime.now(),
      eventLocation: _asNullableString(_json['place']),
    );
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final s = value.toString();
    return s.isEmpty ? null : s;
  }
}
