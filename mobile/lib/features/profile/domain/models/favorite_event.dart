import 'package:flutter/foundation.dart';

/// Элемент списка «Избранное».
///
/// Реальный API GET /api/favorites отдаёт сами события (plain EventPost +
/// favoritedAt) — отдельной записи watchlist в ответе нет, а удаление идёт
/// по eventPostId. Поэтому [id] == [eventId] (id события).
@immutable
class FavoriteEvent {
  const FavoriteEvent({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventLocation,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String? eventLocation;
}
