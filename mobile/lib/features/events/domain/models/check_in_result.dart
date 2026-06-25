import 'package:flutter/foundation.dart';

/// Результат проверки билета (POST /api/events/check-in).
@immutable
class CheckInResult {
  const CheckInResult({
    required this.attendeeUsername,
    required this.eventTitle,
    required this.success,
  });

  final String attendeeUsername;
  final String eventTitle;
  final bool success;
}
