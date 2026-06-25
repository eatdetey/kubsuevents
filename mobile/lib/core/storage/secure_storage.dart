import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Безопасное хранилище для JWT и роли. Используется синглтон [instance].
/// Сюда НИКОГДА не кэшируются списки/статусы — только секреты (RULE 4).
class SecureStorage {
  SecureStorage._();

  static final SecureStorage instance = SecureStorage._();

  static const _tokenKey = 'jwt_token';
  static const _roleKey = 'user_role';

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  Future<void> saveRole(String role) =>
      _storage.write(key: _roleKey, value: role);

  Future<String?> getRole() => _storage.read(key: _roleKey);

  Future<void> clear() => _storage.deleteAll();
}
