import '../../domain/models/check_in_result.dart';

/// Маппинг ответа check-in:
/// { success, attendee: { userId, username }, event: { id, title } }.
class CheckInResultModel {
  const CheckInResultModel(this._json);

  final Map<String, dynamic> _json;

  factory CheckInResultModel.fromJson(Map<String, dynamic> json) =>
      CheckInResultModel(json);

  CheckInResult toDomain() {
    final attendee = _json['attendee'];
    final event = _json['event'];
    return CheckInResult(
      attendeeUsername: (attendee is Map ? attendee['username'] : null)
              ?.toString() ??
          'Гость',
      eventTitle:
          (event is Map ? event['title'] : null)?.toString() ?? 'Мероприятие',
      success: _json['success'] == true,
    );
  }
}
