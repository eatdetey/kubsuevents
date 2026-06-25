import 'package:flutter/foundation.dart';

/// Регистрация пользователя на событие («Мои регистрации»).
/// Источник: GET /api/users/me/registrations →
/// { ticketUuid, registeredAt, isAttended, event:{id,title,starts,place,img} }.
@immutable
class Registration {
  const Registration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventLocation,
    required this.ticketUuid,
    required this.isAttended,
    required this.registeredAt,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String? eventLocation;
  final String ticketUuid;
  final bool isAttended;
  final DateTime registeredAt;
}
