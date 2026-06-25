// TODO: Запустите 'flutterfire configure' для генерации google-services.json
// (Android) и GoogleService-Info.plist (iOS) ПЕРЕД запуском приложения.
// Без этого Firebase.initializeApp() выбросит исключение (оно перехватывается,
// приложение продолжит работать без push-уведомлений).
// См.: https://firebase.flutter.dev/docs/overview
//
// ВНИМАНИЕ: на бэкенде маршрут POST /api/devices ещё НЕ реализован
// (модель UserDevice есть, роут не подключён) — регистрация токена будет
// тихо падать до его добавления.

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../../shared/navigation/route_names.dart';

/// Фоновый обработчик сообщений. Должен быть top-level + vm:entry-point.
/// Здесь нет доступа к провайдерам/навигации — только логирование.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('[FCM] background message: ${message.messageId}');
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final StreamController<RemoteMessage> _messageController =
      StreamController<RemoteMessage>.broadcast();

  /// Сообщения, пришедшие в foreground — для показа in-app баннера.
  Stream<RemoteMessage> get onMessage => _messageController.stream;

  Future<void> initialize() async {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _requestPermission();
    await _registerToken();
    _listenForeground();
    FirebaseMessaging.onMessageOpenedApp.listen(handleNavigation);
    FirebaseMessaging.instance.onTokenRefresh.listen((_) => _registerToken());
  }

  Future<void> _requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('[FCM] permission: ${settings.authorizationStatus}');
  }

  Future<void> _registerToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      final deviceType =
          defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
      final deviceId = 'device_${DateTime.now().millisecondsSinceEpoch}';
      await ApiClient.instance.post(
        ApiEndpoints.devices,
        data: {
          'fcmToken': token,
          'deviceType': deviceType,
          'deviceId': deviceId,
        },
      );
    } catch (_) {
      // Тихо: приложение работает и без регистрации FCM-токена
      // (а на бэкенде маршрут /api/devices пока отсутствует).
    }
  }

  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((message) {
      _messageController.add(message);
    });
  }

  /// Навигация по тапу на уведомление. Использует корневой navigatorKey,
  /// поэтому не требует передачи BuildContext извне.
  void handleNavigation(RemoteMessage message) {
    final data = message.data;
    final id = data['id'];
    final type = data['type'];
    if (id == null) return;
    final context = ApiClient.instance.navigatorKey.currentContext;
    if (context == null) return;

    if (type == 'news') {
      context.pushNamed(RouteNames.newsDetail, pathParameters: {'id': '$id'});
    } else if (type == 'event') {
      context.pushNamed(RouteNames.eventDetail, pathParameters: {'id': '$id'});
    }
  }
}
