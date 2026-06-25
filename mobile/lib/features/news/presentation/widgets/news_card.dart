import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/cached_image_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/news_post.dart';
import '../providers/news_provider.dart';
import 'like_button.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.post, required this.onTap});

  final NewsPost post;
  final VoidCallback onTap;

  void _onLike(BuildContext context) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Войдите, чтобы поставить лайк')),
      );
      return;
    }
    context.read<NewsProvider>().toggleLike(post.id);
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
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedImageWidget(
              imageUrl: post.imageUrl,
              height: AppDimensions.listImageHeight,
              isNews: true,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDimensions.cardRadius),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.categories.isNotEmpty) ...[
                    AppBadge(
                      label: post.categories.first,
                      backgroundColor: AppColors.categoryBadgeBackground,
                      textColor: AppColors.categoryBadgeText,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    post.title,
                    style: AppTextStyles.headingMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormatter.toListDate(post.createdAt),
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.content,
                    style: AppTextStyles.bodySmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      LikeButton(
                        isLiked: post.isLiked,
                        count: post.likesCount,
                        onToggle: () => _onLike(context),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.mode_comment_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${post.commentsCount}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
