import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/navigation/route_names.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/category_filter_bar.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../providers/events_provider.dart';
import '../widgets/event_card.dart';

class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  StreamSubscription? _errorSub;

  @override
  void initState() {
    super.initState();
    final provider = context.read<EventsProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.loadEvents();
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
    final provider = context.watch<EventsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Consumer<AuthProvider>(
        builder: (_, auth, __) {
          if (!auth.hasMinRole(UserRole.security)) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton(
            backgroundColor: AppColors.primary,
            onPressed: () => context.pushNamed(RouteNames.scanner),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white),
          );
        },
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadEvents(
          categoryId: provider.currentCategory,
          refresh: true,
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text('События', style: AppTextStyles.headingLarge),
              floating: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  OfflineBanner(
                    onReconnect: () => provider.loadEvents(
                      categoryId: provider.currentCategory,
                      refresh: true,
                    ),
                  ),
                  CategoryFilterBar(
                    persistKey: 'events',
                    selectedCategoryId: provider.currentCategory,
                    onSelected: (id) =>
                        provider.loadEvents(categoryId: id, refresh: true),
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

  Widget _buildBody(EventsProvider provider) {
    if (provider.isLoadingList && provider.eventsList.isEmpty) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.screenPadding),
        sliver: SliverToBoxAdapter(
          child: Column(
            children: [CardShimmer(), CardShimmer(), CardShimmer()],
          ),
        ),
      );
    }

    if (provider.error != null && provider.eventsList.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorStateWidget(
          message: provider.error!,
          onRetry: () => provider.loadEvents(
            categoryId: provider.currentCategory,
            refresh: true,
          ),
        ),
      );
    }

    if (provider.eventsList.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          message: 'Событий пока нет',
          icon: Icons.calendar_today,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenPadding,
      ),
      sliver: SliverList.builder(
        itemCount: provider.eventsList.length,
        itemBuilder: (context, index) {
          final event = provider.eventsList[index];
          return EventCard(
            event: event,
            onTap: () => context.pushNamed(
              RouteNames.eventDetail,
              pathParameters: {'id': event.id},
            ),
          );
        },
      ),
    );
  }
}
