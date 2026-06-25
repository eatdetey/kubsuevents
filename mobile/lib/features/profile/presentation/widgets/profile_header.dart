import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../auth/domain/models/user.dart';
import '../../../auth/domain/models/user_role.dart';

/// Карточка-шапка профиля: аватар, имя + бейдж роли, email, «С нами с …»
/// и кнопка смены email.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    required this.onEditEmail,
  });

  final User user;
  final VoidCallback onEditEmail;

  @override
  Widget build(BuildContext context) {
    final initial =
        user.username.isNotEmpty ? user.username[0].toUpperCase() : '?';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: AppDimensions.cardShadowBlur,
            offset: const Offset(0, AppDimensions.cardShadowOffsetY),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppDimensions.cardPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.avatarBackground,
            child: Text(
              initial,
              style: AppTextStyles.headingLarge.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.username,
                        style: AppTextStyles.headingSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppBadge(
                      label: user.role.apiValue,
                      backgroundColor: user.role.badgeBackground,
                      textColor: user.role.badgeTextColor,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(user.email, style: AppTextStyles.bodySmall),
                const SizedBox(height: 2),
                Text(
                  DateFormatter.toMemberSince(user.createdAt),
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: onEditEmail,
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                  ),
                  child: const Text('Изменить email'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
