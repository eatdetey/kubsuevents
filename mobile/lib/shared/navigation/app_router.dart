import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage.dart';
import '../../features/auth/domain/models/user_role.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/events_list_screen.dart';
import '../../features/events/presentation/screens/qr_scanner_screen.dart';
import '../../features/news/presentation/screens/news_detail_screen.dart';
import '../../features/news/presentation/screens/news_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import 'bottom_nav_shell.dart';
import 'route_names.dart';

/// Единая конфигурация навигации. Защищённые маршруты редиректят на /login,
/// если токена нет (RULE 7).
final GoRouter appRouter = GoRouter(
  navigatorKey: ApiClient.instance.navigatorKey,
  initialLocation: RoutePaths.events,
  redirect: (context, state) async {
    final token = await SecureStorage.instance.getToken();
    final location = state.matchedLocation;
    final isAuthRoute =
        location == RoutePaths.login || location == RoutePaths.register;

    if (token == null && !isAuthRoute) return RoutePaths.login;
    if (token != null && isAuthRoute) return RoutePaths.events;
    return null;
  },
  routes: [
    GoRoute(
      path: RoutePaths.login,
      name: RouteNames.login,
      builder: (_, __) => const LoginScreen(),
    ),
    GoRoute(
      path: RoutePaths.register,
      name: RouteNames.register,
      builder: (_, __) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/events/:id',
      name: RouteNames.eventDetail,
      builder: (_, state) =>
          EventDetailScreen(id: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/news/:id',
      name: RouteNames.newsDetail,
      builder: (_, state) =>
          NewsDetailScreen(id: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/scanner',
      name: RouteNames.scanner,
      // Доступ только для ролей ≥ SECURITY (FAB и так скрыт, но защищаем
      // и сам маршрут от прямого перехода).
      redirect: (context, state) {
        final auth = context.read<AuthProvider>();
        if (!auth.hasMinRole(UserRole.security)) return RoutePaths.events;
        return null;
      },
      builder: (_, __) => const QrScannerScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (_, __, navigationShell) => BottomNavShell(navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.events,
              name: RouteNames.events,
              builder: (_, __) => const EventsListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.news,
              name: RouteNames.news,
              builder: (_, __) => const NewsListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RoutePaths.profile,
              name: RouteNames.profile,
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
