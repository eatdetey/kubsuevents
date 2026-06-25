import 'dart:async';

import 'package:flutter/foundation.dart';

/// Откладывает вызов [action] до тех пор, пока в течение [delay]
/// не перестанут поступать новые вызовы. Используется для поиска/фильтров.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 350)});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
