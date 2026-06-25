import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../error/app_exception.dart';
import '../storage/secure_storage.dart';
import 'connectivity_service.dart';

/// Синглтон-обёртка над Dio.
///
/// baseUrl: продакшен-сервер КубГУ за HTTPS-доменом kubsuevents.ru.
class ApiClient {
  ApiClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        // Не бросаем на статусах < 500 автоматически — ошибки маппит
        // ErrorInterceptor единообразно через AppException.
      ),
    );
    _setupInterceptors();
  }

  static final ApiClient instance = ApiClient._();

  static const String baseUrl = 'https://kubsuevents.ru';

  late final Dio _dio;

  /// Ключ корневого навигатора — передаётся в GoRouter и используется
  /// для редиректа на /login при 401.
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.instance.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          // 401 — токен протух/невалиден: чистим хранилище и уводим на /login.
          if (error.response?.statusCode == 401) {
            await SecureStorage.instance.clear();
            final context = navigatorKey.currentContext;
            if (context != null && context.mounted) {
              context.go('/login');
            }
          }
          // Превращаем любую DioException в доменное AppException.
          var appException = AppException.fromDioException(error);
          // При сетевой ошибке уточняем: реально оффлайн или сервер недоступен.
          if (appException is NetworkException) {
            final online = await ConnectivityService.instance.currentlyOnline;
            if (!online) {
              appException = const NetworkException(
                'Нет подключения к интернету. Показаны сохранённые данные.',
              );
            }
          }
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              error: appException,
              response: error.response,
              type: error.type,
            ),
          );
        },
      ),
    );
  }

  /// Достаёт AppException из перехваченной DioException (или формирует общее).
  AppException _asAppException(Object e) {
    if (e is DioException) {
      final inner = e.error;
      if (inner is AppException) return inner;
      return AppException.fromDioException(e);
    }
    if (e is AppException) return e;
    return const ServerException('Неизвестная ошибка сети.');
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? params}) async {
    try {
      final response = await _dio.get(path, queryParameters: params);
      return response.data;
    } catch (e) {
      throw _asAppException(e);
    }
  }

  Future<dynamic> post(String path, {dynamic data}) async {
    try {
      final response = await _dio.post(path, data: data);
      return response.data;
    } catch (e) {
      throw _asAppException(e);
    }
  }

  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      return response.data;
    } catch (e) {
      throw _asAppException(e);
    }
  }

  Future<dynamic> delete(String path, {dynamic data}) async {
    try {
      final response = await _dio.delete(path, data: data);
      return response.data;
    } catch (e) {
      throw _asAppException(e);
    }
  }
}
