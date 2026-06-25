import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'notification_service.dart';

/// Оборачивает MaterialApp и показывает выезжающий сверху in-app баннер
/// при получении push в foreground. Авто-скрытие через 4 секунды.
class NotificationBanner extends StatefulWidget {
  const NotificationBanner({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<NotificationBanner> {
  StreamSubscription<RemoteMessage>? _sub;
  RemoteMessage? _current;
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _sub = NotificationService.instance.onMessage.listen(_show);
  }

  @override
  void dispose() {
    _sub?.cancel();
    _autoDismiss?.cancel();
    super.dispose();
  }

  void _show(RemoteMessage message) {
    setState(() => _current = message);
    _autoDismiss?.cancel();
    _autoDismiss = Timer(const Duration(seconds: 4), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    setState(() => _current = null);
  }

  void _onTap() {
    final message = _current;
    if (message == null) return;
    _dismiss();
    NotificationService.instance.handleNavigation(message);
  }

  @override
  Widget build(BuildContext context) {
    final message = _current;
    final notification = message?.notification;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          widget.child,
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            top: message == null ? -120 : 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: _onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 12),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notification?.title ?? 'Уведомление',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (notification?.body != null)
                                Text(
                                  notification!.body!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _dismiss,
                          child: const Icon(Icons.close,
                              size: 18, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
