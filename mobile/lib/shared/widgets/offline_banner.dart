import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/connectivity_service.dart';

/// Постоянная плашка «нет интернета». Появляется при оффлайне; при
/// восстановлении связи скрывается и вызывает [onReconnect] (тихое обновление).
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, this.onReconnect});

  final VoidCallback? onReconnect;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  StreamSubscription<bool>? _sub;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    ConnectivityService.instance.currentlyOnline.then((online) {
      if (mounted) setState(() => _offline = !online);
    });
    _sub = ConnectivityService.instance.isOnline.listen((online) {
      if (!mounted) return;
      final wasOffline = _offline;
      setState(() => _offline = !online);
      if (wasOffline && online) widget.onReconnect?.call();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_offline) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF3C7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 14, color: Color(0xFFD97706)),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'Нет подключения. Показаны сохранённые данные.',
              style: TextStyle(fontSize: 12, color: Color(0xFFD97706)),
            ),
          ),
        ],
      ),
    );
  }
}
