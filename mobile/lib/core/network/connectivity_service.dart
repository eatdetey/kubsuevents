import 'package:connectivity_plus/connectivity_plus.dart';

/// Отслеживание подключения к сети. connectivity_plus 6.x работает со
/// списком [ConnectivityResult]; «онлайн» = есть хотя бы один не-none.
class ConnectivityService {
  ConnectivityService._();

  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();

  Stream<bool> get isOnline =>
      _connectivity.onConnectivityChanged.map(_isOnline);

  Future<bool> get currentlyOnline async =>
      _isOnline(await _connectivity.checkConnectivity());

  bool _isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);
}
