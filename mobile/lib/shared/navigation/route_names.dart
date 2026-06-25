/// Имена маршрутов GoRouter. Строковые литералы путей живут только в
/// app_router.dart; в остальных местах используем эти имена (RULE 7).
abstract class RouteNames {
  static const String events = 'events';
  static const String eventDetail = 'event-detail';
  static const String news = 'news';
  static const String newsDetail = 'news-detail';
  static const String profile = 'profile';
  static const String login = 'login';
  static const String register = 'register';
  static const String scanner = 'scanner';
}

/// Пути (используются только внутри app_router.dart и для редиректов).
abstract class RoutePaths {
  static const String events = '/events';
  static const String news = '/news';
  static const String profile = '/profile';
  static const String login = '/login';
  static const String register = '/register';
}
