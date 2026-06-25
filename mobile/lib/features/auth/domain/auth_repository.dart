import 'models/user.dart';

/// Контракт авторизации. Реализация — [AuthRepositoryImpl].
abstract class AuthRepository {
  /// Вход: сохраняет токен и возвращает профиль пользователя.
  Future<User> login(String email, String password);

  /// Регистрация: сохраняет токен и возвращает профиль пользователя.
  Future<User> register(String username, String email, String password);

  /// Текущий пользователь по сохранённому токену (GET /api/user/profile).
  Future<User> getMe();

  /// Обновление профиля (PUT /api/user/profile). Возвращает обновлённого user.
  Future<User> updateProfile({String? email, String? username});

  /// Выход: очищает защищённое хранилище.
  Future<void> logout();
}
