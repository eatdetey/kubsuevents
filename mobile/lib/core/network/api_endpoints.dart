/// Пути API. Сверены с реальным бэкендом (server/routes/*, server/modules/*).
///
/// ВАЖНО: пути отличаются от первоначального ТЗ — за основу взят исходный код
/// сервера (он является ground truth):
///   * Новости-CRUD:   /api/newspost      (НЕ /api/news)
///   * События-CRUD:   /api/eventpost     (НЕ /api/events)
///   * Лайки:          /api/news/:id/like
///   * Комментарии:    /api/news/:id/comments
///   * Регистрации:    /api/events/:id/register
///   * Авторизация:    /api/user/login, /api/user/registration, /api/user/auth
class ApiEndpoints {
  ApiEndpoints._();

  // --- Auth (server/routes/userRouter.js) -----------------------------------
  static const String login = '/api/user/login';
  static const String registration = '/api/user/registration';

  /// Проверка/обновление токена — возвращает { token }.
  static const String authCheck = '/api/user/auth';

  /// Профиль текущего пользователя — { id, email, username, role, createdAt }.
  static const String profile = '/api/user/profile';

  // --- News CRUD (server/routes/newspostRouter.js) --------------------------
  static const String newsList = '/api/newspost';
  static String newsDetail(String id) => '/api/newspost/$id';

  // --- Likes (server/modules/likes) -----------------------------------------
  static String newsLike(String id) => '/api/news/$id/like';
  static String newsLikesCount(String id) => '/api/news/$id/likes/count';

  // --- Comments (server/modules/comments) -----------------------------------
  static String newsComments(String id) => '/api/news/$id/comments';
  static String newsCommentDelete(String newsId, String commentId) =>
      '/api/news/$newsId/comments/$commentId';

  // --- Events CRUD (server/routes/eventpostRouter.js) -----------------------
  static const String eventsList = '/api/eventpost';
  static String eventDetail(String id) => '/api/eventpost/$id';

  // --- Registrations (server/modules/registrations) -------------------------
  static String eventRegister(String id) => '/api/events/$id/register';
  static String eventTicket(String id) => '/api/events/$id/ticket';
  static String eventRegistrations(String id) =>
      '/api/events/$id/registrations';
  static const String checkIn = '/api/events/check-in';
  static const String userRegistrations = '/api/users/me/registrations';

  // --- Favorites (server/modules/favorites) ---------------------------------
  static String favoriteAdd(String id) => '/api/favorites/$id';
  static String favoriteRemove(String id) => '/api/favorites/$id';
  static const String favoritesList = '/api/favorites';

  // --- Categories & preferences (server/modules/categories) -----------------
  static const String categoriesList = '/api/categories';
  static const String userPreferences = '/api/users/me/preferences';

  // --- Devices / push (ВНИМАНИЕ: на бэкенде маршрут ещё НЕ реализован —
  // регистрация токена будет тихо завершаться ошибкой до его добавления). ----
  static const String devices = '/api/devices';
  static String deviceDelete(String id) => '/api/devices/$id';
}
