import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Единый набор текстовых стилей. Размеры/начертания — из дизайн-системы.
abstract class AppTextStyles {
  /// Заголовки экранов — 22px / w700.
  static const TextStyle headingLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// Заголовки карточек, секций — 18px / w600.
  static const TextStyle headingMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Подзаголовки — 16px / w600.
  static const TextStyle headingSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Основной текст — 15px / w400, межстрочный 1.6.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppColors.textPrimary,
  );

  /// Мелкий текст: даты, локации, мета — 13px / w400.
  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// Текст бейджей — 12px / w500.
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );
}
