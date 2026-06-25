import 'package:flutter/foundation.dart';

/// Доменная модель события.
///
/// Реальный API (server/controllers/eventpostController.js):
///   * `starts` → [date], `place` → [location], `img` → [imageUrl];
///   * `registration_required` → [registrationRequired],
///     `max_participants` → [maxParticipants], `registeredCount` →
///     [registrationsCount];
///   * `latitude`/`longitude` приходят строками (DECIMAL) → парсятся в double?;
///   * поля организатора в API нет → [organizerName] по умолчанию «КубГУ».
@immutable
class EventPost {
  const EventPost({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.location,
    required this.categories,
    required this.registrationRequired,
    required this.maxParticipants,
    required this.registrationsCount,
    required this.latitude,
    required this.longitude,
    required this.isFavorited,
    required this.isRegistered,
    required this.organizerName,
  });

  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final DateTime date;
  final String? location;
  final List<String> categories;
  final bool registrationRequired;
  final int? maxParticipants;
  final int registrationsCount;
  final double? latitude;
  final double? longitude;
  final bool isFavorited;
  final bool isRegistered;
  final String organizerName;

  EventPost copyWith({
    bool? isFavorited,
    bool? isRegistered,
    int? registrationsCount,
  }) {
    return EventPost(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      date: date,
      location: location,
      categories: categories,
      registrationRequired: registrationRequired,
      maxParticipants: maxParticipants,
      registrationsCount: registrationsCount ?? this.registrationsCount,
      latitude: latitude,
      longitude: longitude,
      isFavorited: isFavorited ?? this.isFavorited,
      isRegistered: isRegistered ?? this.isRegistered,
      organizerName: organizerName,
    );
  }
}
