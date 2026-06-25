import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../providers/profile_provider.dart';

/// Секция «Интересы»: выбор категорий чипами + сохранение предпочтений.
class PreferencesSection extends StatefulWidget {
  const PreferencesSection({super.key});

  @override
  State<PreferencesSection> createState() => _PreferencesSectionState();
}

class _PreferencesSectionState extends State<PreferencesSection> {
  /// Выбранные id категорий. null до первой инициализации из провайдера.
  Set<String>? _selected;

  /// Сохранённый набор — для определения изменений (активность кнопки).
  Set<String> _initial = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadPreferences();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    if (provider.isLoadingPreferences && provider.allCategories.isEmpty) {
      return const LoadingShimmer(height: 80);
    }

    if (provider.preferencesError != null && provider.allCategories.isEmpty) {
      return ErrorStateWidget(
        message: provider.preferencesError!,
        onRetry: () => context.read<ProfileProvider>().loadPreferences(),
      );
    }

    // Сидируем выбор из загруженных предпочтений один раз.
    if (_selected == null && !provider.isLoadingPreferences) {
      _initial = provider.preferences.map((p) => p.categoryId).toSet();
      _selected = {..._initial};
    }
    final selected = _selected ?? _initial;
    final changed = !setEquals(selected, _initial);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Выберите интересующие категории',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in provider.allCategories)
              _buildChip(category.categoryId, category.categoryName, selected),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: changed
                ? () {
                    final ids = selected.toList();
                    setState(() => _initial = {...selected});
                    context.read<ProfileProvider>().updatePreferences(ids);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Сохранить интересы'),
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String id, String name, Set<String> selected) {
    final isSelected = selected.contains(id);
    return FilterChip(
      label: Text(name),
      selected: isSelected,
      onSelected: (value) {
        setState(() {
          final next = {..._selected ?? _initial};
          if (value) {
            next.add(id);
          } else {
            next.remove(id);
          }
          _selected = next;
        });
      },
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: AppTextStyles.bodySmall.copyWith(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
    );
  }
}
