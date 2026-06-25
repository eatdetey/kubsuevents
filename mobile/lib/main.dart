import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/notifications/notification_banner.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/cache_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/events/data/events_repository_impl.dart';
import 'features/events/presentation/providers/events_provider.dart';
import 'features/news/data/news_repository_impl.dart';
import 'features/news/presentation/providers/news_provider.dart';
import 'features/profile/data/profile_repository_impl.dart';
import 'features/profile/presentation/providers/profile_provider.dart';
import 'shared/navigation/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheStorage.init();
  await initializeDateFormatting('ru_RU');
  // Если Firebase не сконфигурирован (нет google-services.json) — приложение
  // всё равно запускается, просто без push-уведомлений.
  try {
    await NotificationService.instance.initialize();
  } catch (_) {
    // ignore: FCM недоступен.
  }
  runApp(const KubGUApp());
}

class KubGUApp extends StatelessWidget {
  const KubGUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthRepositoryImpl())..loadCurrentUser(),
        ),
        ChangeNotifierProvider(
          create: (_) => NewsProvider(NewsRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => EventsProvider(EventsRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(ProfileRepositoryImpl()),
        ),
      ],
      child: NotificationBanner(
        child: MaterialApp.router(
          title: 'КубГУ',
          theme: AppTheme.light(),
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
