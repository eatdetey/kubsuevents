import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Блок «Организатор» на экране деталей события.
class OrganizerSection extends StatelessWidget {
  const OrganizerSection({super.key, required this.organizerName});

  final String organizerName;

  @override
  Widget build(BuildContext context) {
    final initial =
        organizerName.isNotEmpty ? organizerName[0].toUpperCase() : '?';

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.avatarBackground,
          child: Text(
            initial,
            style: AppTextStyles.headingSmall.copyWith(color: AppColors.primary),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              organizerName,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text('Организатор мероприятия', style: AppTextStyles.bodySmall),
          ],
        ),
      ],
    );
  }
}
