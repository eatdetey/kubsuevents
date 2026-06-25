import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/models/user.dart';
import '../domain/models/user_role.dart';
import 'models/auth_request_model.dart';
import 'models/auth_response_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _api = ApiClient.instance;
  final SecureStorage _storage = SecureStorage.instance;

  @override
  Future<User> login(String email, String password) async {
    final data = await _api.post(
      ApiEndpoints.login,
      data: LoginRequest(email: email, password: password).toJson(),
    );
    return _persistTokenAndLoadUser(data);
  }

  @override
  Future<User> register(String username, String email, String password) async {
    final data = await _api.post(
      ApiEndpoints.registration,
      data: RegisterRequest(
        username: username,
        email: email,
        password: password,
      ).toJson(),
    );
    return _persistTokenAndLoadUser(data);
  }

  @override
  Future<User> getMe() async {
    final data = await _api.get(ApiEndpoints.profile);
    if (data is Map<String, dynamic>) {
      return User.fromJson(data);
    }
    throw const ServerException('Не удалось загрузить профиль.');
  }

  @override
  Future<User> updateProfile({String? email, String? username}) async {
    final body = <String, dynamic>{};
    if (email != null) body['email'] = email;
    if (username != null) body['username'] = username;
    final data = await _api.put(ApiEndpoints.profile, data: body);
    if (data is Map<String, dynamic>) {
      final user = User.fromJson(data);
      await _storage.saveRole(user.role.apiValue);
      return user;
    }
    throw const ServerException('Не удалось обновить профиль.');
  }

  @override
  Future<void> logout() => _storage.clear();

  /// Сохраняет токен из ответа { token } и догружает профиль пользователя.
  Future<User> _persistTokenAndLoadUser(dynamic data) async {
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Некорректный ответ сервера.');
    }
    final auth = AuthResponse.fromJson(data);
    if (auth.token.isEmpty) {
      throw const AuthException('Сервер не вернул токен.');
    }
    await _storage.saveToken(auth.token);
    final user = await getMe();
    await _storage.saveRole(user.role.apiValue);
    return user;
  }
}
