/// Ответ на login / registration / auth.
///
/// ВАЖНО: реальный бэкенд возвращает ТОЛЬКО `{ token }` (без объекта user).
/// Данные пользователя догружаются отдельным запросом GET /api/user/profile.
class AuthResponse {
  const AuthResponse({required this.token});

  final String token;

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      AuthResponse(token: (json['token'] ?? '').toString());
}
