import 'package:flutter/material.dart';

/// Single source of truth for every color used in the app.
/// Никакие цвета не должны хардкодиться вне этого файла (RULE: design system).
abstract class AppColors {
  // --- Brand / core ---------------------------------------------------------
  /// Кнопки, активный таб, активный pill, ссылки.
  static const Color primary = Color(0xFF2D6BE4);

  /// Фон Scaffold (серо-голубой).
  static const Color background = Color(0xFFF5F6FA);

  /// Фон карточек / поверхностей.
  static const Color surface = Color(0xFFFFFFFF);

  // --- Text -----------------------------------------------------------------
  /// Основной текст (заголовки, тело).
  static const Color textPrimary = Color(0xFF1A1A2E);

  /// Второстепенный текст: даты, локации, мета-информация.
  static const Color textSecondary = Color(0xFF6B7280);

  // --- Badges ---------------------------------------------------------------
  /// Фон бейджа категории (светло-сине-серый).
  static const Color categoryBadgeBackground = Color(0xFFEEF2FF);

  /// Текст бейджа категории (синий).
  static const Color categoryBadgeText = Color(0xFF2D6BE4);

  /// Фон бейджа «Нужна регистрация» (светло-янтарный).
  static const Color registrationBadgeBackground = Color(0xFFFFF3E0);

  /// Текст бейджа «Нужна регистрация» (янтарный).
  static const Color registrationBadgeText = Color(0xFFE65100);

  // --- Favorite / like ------------------------------------------------------
  /// Активное (заполненное) сердце / закладка.
  static const Color favoriteActive = Color(0xFFE53935);

  /// Неактивное (контурное) сердце.
  static const Color favoriteInactive = Color(0xFF9E9E9E);

  // --- Borders / neutrals ---------------------------------------------------
  /// Границы полей ввода, pill-ов, верхняя граница нижней навигации.
  static const Color border = Color(0xFFE5E7EB);

  /// Цвет иконок/текста в неактивном состоянии нижней навигации.
  static const Color iconInactive = Color(0xFF9E9E9E);

  // --- Image placeholder ----------------------------------------------------
  /// Фон плейсхолдера изображения (светло-сине-серый, как на скриншотах).
  static const Color placeholderBackground = Color(0xFFE8EEF8);

  /// Иконка внутри плейсхолдера изображения.
  static const Color placeholderIcon = Color(0xFFB0BEC5);

  // --- Role badges (профиль) ------------------------------------------------
  static const Color roleUserBackground = Color(0xFFE5E7EB);
  static const Color roleUserText = Color(0xFF374151);

  static const Color roleEditorBackground = Color(0xFFDBEAFE);
  static const Color roleEditorText = Color(0xFF1D4ED8);

  static const Color roleModBackground = Color(0xFFFEF3C7);
  static const Color roleModText = Color(0xFFD97706);

  static const Color roleSecurityBackground = Color(0xFFD1FAE5);
  static const Color roleSecurityText = Color(0xFF065F46);

  static const Color roleAdminBackground = Color(0xFFFEE2E2);
  static const Color roleAdminText = Color(0xFF991B1B);

  // --- Misc -----------------------------------------------------------------
  /// Опасное действие (отмена регистрации, удаление).
  static const Color danger = Color(0xFFE53935);

  /// Тень карточки. final (не const) — withValues вычисляется в рантайме.
  static final Color cardShadow = Colors.black.withValues(alpha: 0.07);

  /// Подложка аватаров (CircleAvatar). final по той же причине.
  static final Color avatarBackground = primary.withValues(alpha: 0.15);
}
