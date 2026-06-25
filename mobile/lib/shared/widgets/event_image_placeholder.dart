import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Плейсхолдер изображения (RULE 9): светло-сине-серый фон + иконка.
/// Для новостей — иконка статьи, для событий — календарь.
class EventImagePlaceholder extends StatelessWidget {
  const EventImagePlaceholder({
    super.key,
    required this.height,
    this.isNews = false,
  });

  final double height;
  final bool isNews;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.placeholderBackground,
      alignment: Alignment.center,
      child: Icon(
        isNews ? Icons.article : Icons.calendar_today,
        color: AppColors.placeholderIcon,
        size: 48,
      ),
    );
  }
}
