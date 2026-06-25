import 'package:intl/intl.dart';

/// Форматирование дат. Локаль ru_RU инициализируется в main()
/// через initializeDateFormatting('ru_RU').
class DateFormatter {
  DateFormatter._();

  /// Карточки списков: 12.06.2026.
  static String toListDate(DateTime date) =>
      DateFormat('dd.MM.yyyy').format(date);

  /// Экран деталей: пятница, 12 июня 2026 г., 10:00.
  static String toDetailDate(DateTime date) =>
      DateFormat('EEEE, d MMMM yyyy г., HH:mm', 'ru_RU').format(date);

  /// Даты в профиле: 12.06.2026, 18:21:06.
  static String toProfileDate(DateTime date) =>
      DateFormat('dd.MM.yyyy, HH:mm:ss').format(date);

  /// «С нами с 17.05.2025».
  static String toMemberSince(DateTime date) =>
      'С нами с ${DateFormat('dd.MM.yyyy').format(date)}';

  /// Безопасный парсинг ISO-строки даты. Возвращает null при ошибке.
  static DateTime? tryParseISO(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}
