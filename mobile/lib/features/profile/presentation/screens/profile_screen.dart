import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../providers/profile_provider.dart';
import '../widgets/favorite_tile.dart';
import '../widgets/preferences_section.dart';
import '../widgets/registration_tile.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  StreamSubscription? _errorSub;
  StreamSubscription? _successSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProfileProvider>();
      // Параллельная загрузка (preferences грузит PreferencesSection сам).
      provider.loadRegistrations();
      provider.loadFavorites();
      _errorSub = provider.onError.listen(_snack);
      _successSub = provider.onSuccess.listen(_snack);
    });
  }

  @override
  void dispose() {
    _errorSub?.cancel();
    _successSub?.cancel();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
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
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ProfileProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenPadding,
            vertical: AppDimensions.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (user != null) _userCard(user) else _noUserCard(),
              const SizedBox(height: 24),
              _registrationsSection(provider),
              const SizedBox(height: 24),
              _favoritesSection(provider),
              const SizedBox(height: 24),
              const SectionHeader(icon: Icons.tune, title: 'Интересы'),
              const SizedBox(height: 12),
              const PreferencesSection(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.read<AuthProvider>().logout(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: const Text('Выйти'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noUserCard() => _card(
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Text('Профиль недоступен'),
        ),
      );

  Widget _userCard(dynamic user) {
    final initial =
        user.username.isNotEmpty ? user.username[0].toUpperCase() : '?';
    final UserRole role = user.role;

    return _card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.avatarBackground,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.username,
                          style: AppTextStyles.bodyLarge
                              .copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppBadge(
                        label: role.displayName,
                        backgroundColor: role.badgeBackground,
                        textColor: role.badgeTextColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(user.email, style: AppTextStyles.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    DateFormatter.toMemberSince(user.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _showChangeEmailDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: const Text('Изменить email'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _registrationsSection(ProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.menu_book_outlined,
          title: 'Мои регистрации',
          count: provider.registrations.length,
        ),
        const SizedBox(height: 12),
        if (provider.isLoadingRegistrations && provider.registrations.isEmpty)
          const Column(
            children: [
              LoadingShimmer(height: 72, borderRadius: 16),
              SizedBox(height: 12),
              LoadingShimmer(height: 72, borderRadius: 16),
            ],
          )
        else if (provider.registrationsError != null &&
            provider.registrations.isEmpty)
          ErrorStateWidget(
            message: provider.registrationsError!,
            onRetry: () =>
                context.read<ProfileProvider>().loadRegistrations(),
          )
        else if (provider.registrations.isEmpty)
          const EmptyStateWidget(
            message: 'Вы ещё не регистрировались на мероприятия',
            icon: Icons.calendar_today_outlined,
          )
        else
          _card(
            child: Column(
              children: [
                for (int i = 0; i < provider.registrations.length; i++) ...[
                  if (i > 0)
                    const Divider(
                        height: 1, indent: 16, endIndent: 16,
                        color: AppColors.border),
                  RegistrationTile(
                    registration: provider.registrations[i],
                    onShowTicket: () =>
                        _showTicketModal(provider.registrations[i].eventId),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _favoritesSection(ProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.favorite_border,
          title: 'Избранное',
          count: provider.favorites.length,
        ),
        const SizedBox(height: 12),
        if (provider.isLoadingFavorites && provider.favorites.isEmpty)
          const Column(
            children: [
              LoadingShimmer(height: 64, borderRadius: 16),
              SizedBox(height: 12),
              LoadingShimmer(height: 64, borderRadius: 16),
            ],
          )
        else if (provider.favorites.isEmpty)
          const EmptyStateWidget(
            message: 'Здесь будут сохранённые мероприятия',
            icon: Icons.bookmark_border,
          )
        else
          _card(
            child: Column(
              children: [
                for (int i = 0; i < provider.favorites.length; i++) ...[
                  if (i > 0)
                    const Divider(
                        height: 1, indent: 16, endIndent: 16,
                        color: AppColors.border),
                  FavoriteTile(
                    favorite: provider.favorites[i],
                    onRemove: () => context
                        .read<ProfileProvider>()
                        .removeFavorite(provider.favorites[i].eventId),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  // --- Ticket modal (5.7) ----------------------------------------------------
  Future<void> _showTicketModal(String eventId) async {
    final provider = context.read<ProfileProvider>();
    provider.loadTicket(eventId);

    // Поднимаем яркость на максимум, чтобы QR лучше сканировался.
    try {
      await ScreenBrightness().setApplicationScreenBrightness(1.0);
    } catch (_) {
      // Плагин может быть недоступен в некоторых окружениях — игнорируем.
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Consumer<ProfileProvider>(
                builder: (context, p, __) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Text('Ваш билет',
                            style: AppTextStyles.headingMedium),
                      ),
                      const SizedBox(height: 24),
                      if (p.isLoadingTicket)
                        const Center(child: CircularProgressIndicator())
                      else if (p.ticketUuid != null) ...[
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: QrImageView(
                              data: p.ticketUuid!,
                              version: QrVersions.auto,
                              size: 220,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          p.ticketUuid!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Покажите этот код при входе на мероприятие',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall,
                        ),
                      ] else
                        Text('Не удалось загрузить билет',
                            style: AppTextStyles.bodySmall),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            p.clearTicket();
                            Navigator.of(context).pop();
                          },
                          child: const Text('Закрыть'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );

    // Возвращаем яркость после закрытия модалки.
    try {
      await ScreenBrightness().resetApplicationScreenBrightness();
    } catch (_) {
      // игнорируем.
    }
  }

  // --- Change email dialog (5.8) --------------------------------------------
  Future<void> _showChangeEmailDialog() async {
    final auth = context.read<AuthProvider>();
    final controller =
        TextEditingController(text: auth.currentUser?.email ?? '');

    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Изменить email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Введите новый email', style: AppTextStyles.bodySmall),
            const SizedBox(height: 12),
            AuthTextField(
              label: 'Новый email',
              controller: controller,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (email == null || email.isEmpty) return;
    if (!email.contains('@')) {
      _snack('Некорректный email');
      return;
    }
    // Бэкенд: PUT /api/user/profile (обновляет email и возвращает профиль).
    final ok = await auth.updateEmail(email);
    if (!mounted) return;
    _snack(ok ? 'Email обновлён' : (auth.error ?? 'Не удалось обновить email'));
  }
}
