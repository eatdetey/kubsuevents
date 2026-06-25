import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/auth_repository.dart';
import '../../domain/models/user.dart';
import '../../domain/models/user_role.dart';

/// Состояние авторизации (RULE 1: вся логика — здесь, не в экранах).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  User? _currentUser;
  User? get currentUser => _currentUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool get isLoggedIn => _currentUser != null;

  bool hasRole(UserRole role) => _currentUser?.role == role;

  bool hasMinRole(UserRole minRole) =>
      _currentUser?.role.isAtLeast(minRole) ?? false;

  /// Тихая загрузка профиля на старте: при ошибке авторизации просто
  /// сбрасываем пользователя, не показывая ошибку (RULE 2 — исключение).
  Future<void> loadCurrentUser() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _repository.getMe();
    } on AuthException {
      await _repository.logout();
      _currentUser = null;
    } catch (_) {
      // Сеть/сервер недоступны — оставляем currentUser как есть (null),
      // редирект на /login отработает по отсутствию токена.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) =>
      _run(() => _repository.login(email, password));

  Future<bool> register(String username, String email, String password) =>
      _run(() => _repository.register(username, email, password));

  /// Смена email в профиле. true при успехе.
  Future<bool> updateEmail(String email) =>
      _run(() => _repository.updateProfile(email: email));

  /// Общий каркас для login/register (RULE 2).
  Future<bool> _run(Future<User> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    var success = false;
    try {
      _currentUser = await action();
      _error = null;
      success = true;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Неизвестная ошибка';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    await _repository.logout();
    _currentUser = null;
    _error = null;
    notifyListeners();
    final context = ApiClient.instance.navigatorKey.currentContext;
    if (context != null && context.mounted) {
      context.go('/login');
    }
  }
}
