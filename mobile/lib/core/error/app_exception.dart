import 'package:dio/dio.dart';

/// Базовый тип ошибок приложения. Пользователю всегда показывается [message]
/// (человекочитаемый, на русском), а не сырой текст исключения (RULE 2).
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => 'AppException($message)';

  /// Преобразует [DioException] в доменное исключение по статус-коду / типу.
  static AppException fromDioException(DioException e) {
    final statusCode = e.response?.statusCode;

    // Ошибки соединения / таймауты — нет ответа от сервера.
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          'Нет соединения с сервером. Проверьте подключение к интернету.',
        );
      default:
        break;
    }

    final serverMessage = _extractServerMessage(e.response?.data);

    switch (statusCode) {
      case 401:
        return AuthException(serverMessage ?? 'Требуется авторизация.');
      case 403:
        return AuthException(serverMessage ?? 'Недостаточно прав.');
      case 404:
        return NotFoundException(serverMessage ?? 'Не найдено.');
      case 400:
      case 422:
        return ValidationException(serverMessage ?? 'Некорректные данные.');
      default:
        return ServerException(
          serverMessage ?? 'Ошибка сервера. Попробуйте позже.',
          statusCode: statusCode,
        );
    }
  }

  /// Бэкенд отдаёт ошибки как `{ "message": "..." }` (ApiError / ServiceError).
  static String? _extractServerMessage(dynamic data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}

/// Проблемы сети / соединения.
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// 401 / 403 — авторизация и доступ.
class AuthException extends AppException {
  const AuthException(super.message);
}

/// 5xx и прочие серверные ошибки.
class ServerException extends AppException {
  final int? statusCode;
  const ServerException(super.message, {this.statusCode});
}

/// 404.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// 400 / 422 — ошибки валидации.
class ValidationException extends AppException {
  const ValidationException(super.message);
}
