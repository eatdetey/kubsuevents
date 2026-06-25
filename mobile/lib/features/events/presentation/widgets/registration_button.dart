import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/event_post.dart';

/// Кнопка регистрации с тремя состояниями: зарегистрирован / мест нет /
/// можно зарегистрироваться. Анимация смены — AnimatedSwitcher (RULE).
class RegistrationButton extends StatelessWidget {
  const RegistrationButton({
    super.key,
    required this.event,
    required this.onToggle,
  });

  final EventPost event;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    if (!event.registrationRequired) return const SizedBox.shrink();

    final bool isFull = event.maxParticipants != null &&
        event.registrationsCount >= event.maxParticipants! &&
        !event.isRegistered;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _buildButton(context, isFull),
    );
  }

  Widget _buildButton(BuildContext context, bool isFull) {
    if (event.isRegistered) {
      return Column(
        key: const ValueKey('registered'),
        children: [
          OutlinedButton(
            onPressed: null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              disabledForegroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size(double.infinity, AppDimensions.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
              ),
            ),
            child: const Text('✓ Вы зарегистрированы'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onToggle,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Отменить регистрацию'),
          ),
        ],
      );
    }

    if (isFull) {
      return ElevatedButton(
        key: const ValueKey('full'),
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.iconInactive,
          disabledBackgroundColor: AppColors.iconInactive,
          disabledForegroundColor: Colors.white,
        ),
        child: const Text('Мест нет'),
      );
    }

    return ElevatedButton(
      key: const ValueKey('register'),
      onPressed: () {
        if (!context.read<AuthProvider>().isLoggedIn) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Войдите, чтобы зарегистрироваться')),
          );
          return;
        }
        onToggle();
      },
      child: const Text('Зарегистрироваться'),
    );
  }
}
