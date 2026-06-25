import 'dart:convert';

import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/storage/cache_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

/// Горизонтальная панель фильтра по категориям.
/// Первый pill — «Все» (selectedCategoryId == null). Категории грузятся с
/// /api/categories и кэшируются (TTL 60 мин). Выбранная категория сохраняется
/// между запусками под ключом 'last_selected_category_$persistKey' (8.5).
class CategoryFilterBar extends StatefulWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategoryId,
    required this.onSelected,
    required this.persistKey,
  });

  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;

  /// Различает экраны: 'events' / 'news'.
  final String persistKey;

  @override
  State<CategoryFilterBar> createState() => _CategoryFilterBarState();
}

class _CategoryFilterBarState extends State<CategoryFilterBar> {
  static const String _cacheKey = 'categories_list';

  /// Каждый элемент: { 'id': String, 'name': String }.
  List<Map<String, String>> _categories = [];

  String get _persistKey => 'last_selected_category_${widget.persistKey}';

  @override
  void initState() {
    super.initState();
    _loadFromCache();
    _fetchFresh();
    _restorePersistedSelection();
  }

  /// Восстанавливает сохранённую категорию и предвыбирает её один раз.
  Future<void> _restorePersistedSelection() async {
    final stored = await CacheStorage.instance.get(_persistKey);
    if (stored == null || stored.isEmpty) return;
    if (!mounted) return;
    if (widget.selectedCategoryId == stored) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSelected(stored);
    });
  }

  Future<void> _loadFromCache() async {
    final cached = await CacheStorage.instance.getIfFresh(_cacheKey);
    if (cached == null) return;
    final parsed = _parse(cached);
    if (parsed.isNotEmpty && mounted) {
      setState(() => _categories = parsed);
    }
  }

  Future<void> _fetchFresh() async {
    try {
      final data = await ApiClient.instance.get(ApiEndpoints.categoriesList);
      if (data is List) {
        await CacheStorage.instance.putWithExpiry(
          _cacheKey,
          jsonEncode(data),
          const Duration(minutes: 60),
        );
        final parsed = _parseList(data);
        if (mounted) setState(() => _categories = parsed);
      }
    } catch (_) {
      // Фильтр не критичен: при ошибке просто остаётся «Все» / кэш.
    }
  }

  List<Map<String, String>> _parse(String raw) {
    try {
      return _parseList(jsonDecode(raw) as List<dynamic>);
    } catch (_) {
      return [];
    }
  }

  List<Map<String, String>> _parseList(List<dynamic> data) {
    return data
        .whereType<Map<String, dynamic>>()
        .map((c) => {
              'id': '${c['id']}',
              'name': (c['name'] ?? '').toString(),
            })
        .where((c) => c['name']!.isNotEmpty)
        .toList();
  }

  void _onTap(String? id) {
    // Персистим выбор (или очищаем при «Все»).
    if (id == null) {
      CacheStorage.instance.delete(_persistKey);
    } else {
      CacheStorage.instance.put(_persistKey, id);
    }
    widget.onSelected(id);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(horizontal: AppDimensions.screenPadding),
        children: [
          _pill(label: 'Все', id: null),
          for (final c in _categories) ...[
            const SizedBox(width: 8),
            _pill(label: c['name']!, id: c['id']),
          ],
        ],
      ),
    );
  }

  Widget _pill({required String label, required String? id}) {
    final bool active = widget.selectedCategoryId == id;
    return GestureDetector(
      onTap: () => _onTap(id),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.pillRadius),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: active ? Colors.white : AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
