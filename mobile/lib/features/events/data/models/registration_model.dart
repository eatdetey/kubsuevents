import '../../domain/models/registration.dart';

/// Маппинг JSON регистрации (личный кабинет) в доменную [Registration].
class RegistrationModel {
  const RegistrationModel(this._json);

  final Map<String, dynamic> _json;

  factory RegistrationModel.fromJson(Map<String, dynamic> json) =>
      RegistrationModel(json);

  Registration toDomain() {
    final event = _json['event'];
    final eventMap = event is Map ? event : const {};
    final ticketUuid = (_json['ticketUuid'] ?? '').toString();

    return Registration(
      // Отдельного id у регистрации в этом ответе нет — используем ticketUuid.
      id: ticketUuid,
      eventId: '${eventMap['id'] ?? ''}',
      eventTitle: (eventMap['title'] ?? '').toString(),
      eventDate: DateTime.tryParse(eventMap['starts']?.toString() ?? '') ??
          DateTime.now(),
      eventLocation: _asNullableString(eventMap['place']),
      ticketUuid: ticketUuid,
      isAttended: _json['isAttended'] == true,
      registeredAt: DateTime.tryParse(_json['registeredAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final s = value.toString();
    return s.isEmpty ? null : s;
  }
}
