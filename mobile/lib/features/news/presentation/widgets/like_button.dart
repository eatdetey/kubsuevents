import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Кнопка лайка с анимацией нажатия (scale 1→1.3→1).
/// Сам тоггл — снаружи через [onToggle] (оптимистичное обновление в провайдере).
class LikeButton extends StatefulWidget {
  const LikeButton({
    super.key,
    required this.isLiked,
    required this.count,
    required this.onToggle,
    this.iconSize = 20,
    this.label,
  });

  final bool isLiked;
  final int count;
  final VoidCallback onToggle;
  final double iconSize;

  /// Если задан — показывается вместо числа (например, «Нравится (5)»).
  final String? label;

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    lowerBound: 1.0,
    upperBound: 1.3,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward().then((_) => _controller.reverse());
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isLiked
        ? AppColors.favoriteActive
        : AppColors.favoriteInactive;

    return InkWell(
      onTap: _handleTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _controller,
              child: Icon(
                widget.isLiked ? Icons.favorite : Icons.favorite_border,
                color: color,
                size: widget.iconSize,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              widget.label ?? '${widget.count}',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
