import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/cached_image_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../domain/models/event_post.dart';
import '../providers/events_provider.dart';
import '../widgets/event_map_widget.dart';
import '../widgets/organizer_section.dart';
import '../widgets/registration_button.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventsProvider>().loadEventDetail(widget.id);
    });
  }

  String _participantsText(EventPost e) {
    if (e.maxParticipants != null) {
      return '${e.registrationsCount} из ${e.maxParticipants} участников';
    }
    return '${e.registrationsCount} участников';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventsProvider>();
    final event = provider.getDetail(widget.id);

    if (provider.isLoadingDetail && event == null) {
      return const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              children: [
                LoadingShimmer(height: 220, borderRadius: 16),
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

    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorStateWidget(
          message: provider.detailError ?? 'Событие не найдено',
          onRetry: () =>
              context.read<EventsProvider>().loadEventDetail(widget.id),
        ),
      );
    }

    final hasCoords = event.latitude != null && event.longitude != null;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Stack(
              children: [
                CachedImageWidget(
                  imageUrl: event.imageUrl,
                  height: AppDimensions.detailImageHeight,
                ),
                Container(
                  margin: const EdgeInsets.only(top: 200),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                      AppDimensions.screenPadding, 20, AppDimensions.screenPadding, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (event.categories.isNotEmpty)
                            AppBadge(
                              label: event.categories.first,
                              backgroundColor:
                                  AppColors.categoryBadgeBackground,
                              textColor: AppColors.categoryBadgeText,
                            )
                          else
                            const SizedBox.shrink(),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Поделиться — скоро'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.share,
                                    color: AppColors.textSecondary),
                              ),
                              GestureDetector(
                                onTap: () => context
                                    .read<EventsProvider>()
                                    .toggleFavorite(event.id),
                                child: Icon(
                                  event.isFavorited
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: event.isFavorited
                                      ? AppColors.primary
                                      : AppColors.iconInactive,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(event.title, style: AppTextStyles.headingLarge),
                      const SizedBox(height: 16),
                      _infoRow(Icons.calendar_today,
                          DateFormatter.toDetailDate(event.date)),
                      if (event.location != null) ...[
                        const SizedBox(height: 8),
                        _infoRow(Icons.location_on, event.location!),
                      ],
                      const SizedBox(height: 8),
                      _infoRow(Icons.people, _participantsText(event)),
                      const Divider(height: 32, color: AppColors.border),
                      Text('О мероприятии', style: AppTextStyles.headingSmall),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: AppTextStyles.bodyLarge,
                      ),
                      const Divider(height: 32, color: AppColors.border),
                      Text('Организатор', style: AppTextStyles.headingSmall),
                      const SizedBox(height: 12),
                      OrganizerSection(organizerName: event.organizerName),
                      if (hasCoords) ...[
                        const Divider(height: 32, color: AppColors.border),
                        Text('Место проведения',
                            style: AppTextStyles.headingSmall),
                        const SizedBox(height: 12),
                        EventMapWidget(
                          lat: event.latitude!,
                          lng: event.longitude!,
                        ),
                      ],
                    ],
                  ),
                ),
                _backButton(context),
              ],
            ),
          ),
          if (event.registrationRequired) _stickyButton(context, event),
        ],
      ),
    );
  }

  Widget _backButton(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 8,
      child: CircleAvatar(
        backgroundColor: Colors.white,
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
      ),
    );
  }

  Widget _stickyButton(BuildContext context, EventPost event) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: RegistrationButton(
              event: event,
              onToggle: () =>
                  context.read<EventsProvider>().toggleRegistration(event.id),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: AppTextStyles.bodySmall)),
      ],
    );
  }
}
