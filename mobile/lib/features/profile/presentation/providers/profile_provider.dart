import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../../events/domain/models/registration.dart';
import '../../domain/models/favorite_event.dart';
import '../../domain/models/user_preference.dart';
import '../../domain/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository);

  final ProfileRepository _repository;

  // --- State -----------------------------------------------------------------
  List<Registration> registrations = [];
  List<FavoriteEvent> favorites = [];
  List<UserPreference> preferences = [];

  /// Все категории (GET /api/categories) для секции «Интересы».
  List<UserPreference> allCategories = [];

  bool isLoadingRegistrations = false;
  bool isLoadingFavorites = false;
  bool isLoadingPreferences = false;

  String? registrationsError;
  String? favoritesError;
  String? preferencesError;

  String? ticketUuid;
  bool isLoadingTicket = false;

  final StreamController<String> _snackbarController =
      StreamController<String>.broadcast();
  Stream<String> get onError => _snackbarController.stream;

  final StreamController<String> _successController =
      StreamController<String>.broadcast();
  Stream<String> get onSuccess => _successController.stream;

  @override
  void dispose() {
    _snackbarController.close();
    _successController.close();
    super.dispose();
  }

  // --- Registrations ---------------------------------------------------------
  Future<void> loadRegistrations() async {
    isLoadingRegistrations = true;
    registrationsError = null;
    notifyListeners();
    try {
      registrations = await _repository.getMyRegistrations();
      registrationsError = null;
    } on AppException catch (e) {
      registrationsError = e.message;
    } catch (_) {
      registrationsError = 'Неизвестная ошибка';
    } finally {
      isLoadingRegistrations = false;
      notifyListeners();
    }
  }

  // --- Favorites -------------------------------------------------------------
  Future<void> loadFavorites() async {
    isLoadingFavorites = true;
    favoritesError = null;
    notifyListeners();
    try {
      favorites = await _repository.getFavorites();
      favoritesError = null;
    } on AppException catch (e) {
      favoritesError = e.message;
    } catch (_) {
      favoritesError = 'Неизвестная ошибка';
    } finally {
      isLoadingFavorites = false;
      notifyListeners();
    }
  }

  Future<void> removeFavorite(String eventId) async {
    final index = favorites.indexWhere((f) => f.eventId == eventId);
    if (index == -1) return;
    final removed = favorites[index];
    favorites = List.of(favorites)..removeAt(index);
    notifyListeners();
    try {
      await _repository.removeFavorite(eventId);
    } catch (e) {
      favorites = List.of(favorites)..insert(index, removed);
      notifyListeners();
      _snackbarController.add(
        e is AppException ? e.message : 'Не удалось удалить из избранного',
      );
    }
  }

  // --- Ticket ----------------------------------------------------------------
  Future<void> loadTicket(String eventId) async {
    isLoadingTicket = true;
    ticketUuid = null;
    notifyListeners();
    try {
      ticketUuid = await _repository.getTicket(eventId);
    } catch (e) {
      _snackbarController.add(
        e is AppException ? e.message : 'Не удалось загрузить билет',
      );
    } finally {
      isLoadingTicket = false;
      notifyListeners();
    }
  }

  void clearTicket() {
    ticketUuid = null;
    notifyListeners();
  }

  // --- Preferences -----------------------------------------------------------
  Future<void> loadPreferences() async {
    isLoadingPreferences = true;
    preferencesError = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getPreferences(),
        _repository.getAllCategories(),
      ]);
      preferences = results[0];
      allCategories = results[1];
      preferencesError = null;
    } on AppException catch (e) {
      preferencesError = e.message;
    } catch (_) {
      preferencesError = 'Неизвестная ошибка';
    } finally {
      isLoadingPreferences = false;
      notifyListeners();
    }
  }

  Future<void> updatePreferences(List<String> categoryIds) async {
    try {
      preferences = await _repository.updatePreferences(categoryIds);
      notifyListeners();
      _successController.add('Интересы сохранены');
    } catch (e) {
      _snackbarController.add(
        e is AppException ? e.message : 'Не удалось сохранить интересы',
      );
    }
  }
}
