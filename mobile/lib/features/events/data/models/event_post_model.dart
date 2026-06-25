import '../../domain/models/event_post.dart';

/// Маппинг сырого JSON события в доменную [EventPost] (null-safe, RULE 10).
class EventPostModel {
  const EventPostModel(this._json);

  final Map<String, dynamic> _json;

  factory EventPostModel.fromJson(Map<String, dynamic> json) =>
      EventPostModel(json);

  EventPost toDomain() {
    return EventPost(
      id: '${_json['id'] ?? ''}',
      title: (_json['title'] ?? '').toString(),
      description: (_json['description'] ?? '').toString(),
      imageUrl: _asNullableString(_json['img']),
      date: DateTime.tryParse(_json['starts']?.toString() ?? '') ??
          DateTime.now(),
      location: _asNullableString(_json['place']),
      categories: _parseCategories(),
      registrationRequired: _json['registration_required'] == true,
      maxParticipants: _asNullableInt(_json['max_participants']),
      registrationsCount: _asInt(_json['registeredCount']),
      latitude: _asNullableDouble(_json['latitude']),
      longitude: _asNullableDouble(_json['longitude']),
      isFavorited: _json['isFavorited'] == true,
      isRegistered: _json['isRegistered'] == true,
      // В API нет поля организатора.
      organizerName: 'КубГУ',
    );
  }

  List<String> _parseCategories() {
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

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final s = value.toString();
    return s.isEmpty ? null : s;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _asNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  /// latitude/longitude приходят строками (DECIMAL) — парсим безопасно.
  static double? _asNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
