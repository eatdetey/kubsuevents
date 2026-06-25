import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../events/domain/models/registration.dart';

/// Строка списка «Мои регистрации».
class RegistrationTile extends StatelessWidget {
  const RegistrationTile({
    super.key,
    required this.registration,
    required this.onShowTicket,
  });

  final Registration registration;
  final VoidCallback onShowTicket;

  @override
  Widget build(BuildContext context) {
    final attended = registration.isAttended;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  registration.eventTitle,
                  style: AppTextStyles.bodyLarge
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.toProfileDate(registration.eventDate),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    AppBadge(
                      label: attended ? 'Посетил' : 'Ожидается',
                      backgroundColor: attended
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFF1F2937),
                      textColor:
                          attended ? const Color(0xFF065F46) : Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: onShowTicket,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            child: const Text('Показать билет'),
          ),
        ],
      ),
    );
  }
}
