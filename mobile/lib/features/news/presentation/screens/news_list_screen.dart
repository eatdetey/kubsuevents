import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/navigation/route_names.dart';
import '../../../../shared/widgets/category_filter_bar.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../providers/news_provider.dart';
import '../widgets/news_card.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  StreamSubscription? _errorSub;

  @override
  void initState() {
    super.initState();
    final provider = context.read<NewsProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.loadNews();
      _errorSub = provider.onError.listen((message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      });
    });
  }

  @override
  void dispose() {
    _errorSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => provider.loadNews(
          categoryId: provider.currentCategory,
          refresh: true,
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text('Новости', style: AppTextStyles.headingLarge),
              floating: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  OfflineBanner(
                    onReconnect: () => provider.loadNews(
                      categoryId: provider.currentCategory,
                      refresh: true,
                    ),
                  ),
                  CategoryFilterBar(
                    persistKey: 'news',
                    selectedCategoryId: provider.currentCategory,
                    onSelected: (id) =>
                        provider.loadNews(categoryId: id, refresh: true),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            _buildBody(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(NewsProvider provider) {
    if (provider.isLoadingList && provider.newsList.isEmpty) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.screenPadding),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [CardShimmer(), CardShimmer(), CardShimmer()],
          ),
        ),
      );
    }

    if (provider.error != null && provider.newsList.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorStateWidget(
          message: provider.error!,
          onRetry: () => provider.loadNews(
            categoryId: provider.currentCategory,
            refresh: true,
          ),
        ),
      );
    }

    if (provider.newsList.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          message: 'Новостей пока нет',
          icon: Icons.article,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenPadding,
      ),
      sliver: SliverList.builder(
        itemCount: provider.newsList.length,
        itemBuilder: (context, index) {
          final post = provider.newsList[index];
          return NewsCard(
            post: post,
            onTap: () => context.pushNamed(
              RouteNames.newsDetail,
              pathParameters: {'id': post.id},
            ),
          );
        },
      ),
    );
  }
}
