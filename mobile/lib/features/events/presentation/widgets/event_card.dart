import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/cached_image_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/event_post.dart';
import '../providers/events_provider.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});

  final EventPost event;
  final VoidCallback onTap;

  void _onFavorite(BuildContext context) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Войдите, чтобы добавить в избранное')),
      );
      return;
    }
    context.read<EventsProvider>().toggleFavorite(event.id);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.cardGap),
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CachedImageWidget(
                imageUrl: event.imageUrl,
                height: AppDimensions.listImageHeight,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimensions.cardRadius),
                ),
              ),
              if (event.categories.isNotEmpty)
                Positioned(
                  top: 12,
                  left: 12,
                  child: AppBadge(
                    label: event.categories.first,
                    backgroundColor: AppColors.registrationBadgeBackground,
                    textColor: AppColors.registrationBadgeText,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: AppTextStyles.headingMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormatter.toListDate(event.date),
                      style: AppTextStyles.bodySmall,
                    ),
                    if (event.location != null) ...[
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location!,
                          style: AppTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                if (event.registrationRequired) ...[
                  const AppBadge(
                    label: 'Нужна регистрация',
                    backgroundColor: AppColors.registrationBadgeBackground,
                    textColor: AppColors.registrationBadgeText,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  event.description,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Подробнее'),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _onFavorite(context),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          event.isFavorited
                              ? Icons.favorite
                              : Icons.favorite_border,
                          key: ValueKey(event.isFavorited),
                          color: event.isFavorited
                              ? AppColors.favoriteActive
                              : AppColors.favoriteInactive,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
