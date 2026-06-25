import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/cached_image_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/news_post.dart';
import '../providers/news_provider.dart';
import '../widgets/comment_section.dart';
import '../widgets/like_button.dart';

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadNewsDetail(widget.id);
    });
  }

  void _onLike(NewsPost post) {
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
    final provider = context.watch<NewsProvider>();
    final post = provider.getDetail(widget.id);

    if (provider.isLoadingDetail && post == null) {
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              children: [
                LoadingShimmer(height: 240, borderRadius: 16),
                SizedBox(height: 16),
                LoadingShimmer(height: 28),
                SizedBox(height: 12),
                LoadingShimmer(height: 16),
              ],
            ),
          ),
        ),
      );
    }

    if (post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorStateWidget(
          message: provider.detailError ?? 'Новость не найдена',
          onRetry: () => context.read<NewsProvider>().loadNewsDetail(widget.id),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: AppDimensions.newsDetailImageHeight,
            pinned: true,
            backgroundColor: AppColors.surface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: CachedImageWidget(
                imageUrl: post.imageUrl,
                height: AppDimensions.newsDetailImageHeight,
                isNews: true,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.categories.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in post.categories)
                          AppBadge(
                            label: c,
                            backgroundColor: AppColors.categoryBadgeBackground,
                            textColor: AppColors.categoryBadgeText,
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Text(post.title, style: AppTextStyles.headingLarge),
                  const SizedBox(height: 8),
                  _infoRow(Icons.calendar_today,
                      DateFormatter.toDetailDate(post.createdAt)),
                  const SizedBox(height: 4),
                  _infoRow(Icons.person, post.authorName),
                  const Divider(height: 32, color: AppColors.border),
                  Text(
                    post.content,
                    style: AppTextStyles.bodyLarge.copyWith(height: 1.7),
                  ),
                  const Divider(height: 32, color: AppColors.border),
                  Center(
                    child: LikeButton(
                      isLiked: post.isLiked,
                      count: post.likesCount,
                      iconSize: 28,
                      label: 'Нравится (${post.likesCount})',
                      onToggle: () => _onLike(post),
                    ),
                  ),
                  const Divider(height: 32, color: AppColors.border),
                  CommentSection(newsId: widget.id),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
      ],
    );
  }
}
