import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'event_image_placeholder.dart';

/// Сетевое изображение с кэшированием и единым плейсхолдером.
/// При null/ошибке показывает [EventImagePlaceholder].
class CachedImageWidget extends StatelessWidget {
  const CachedImageWidget({
    super.key,
    required this.imageUrl,
    required this.height,
    this.borderRadius,
    this.isNews = false,
  });

  final String? imageUrl;
  final double height;
  final BorderRadius? borderRadius;
  final bool isNews;

  @override
  Widget build(BuildContext context) {
    final Widget placeholder =
        EventImagePlaceholder(height: height, isNews: isNews);

    final url = imageUrl;
    final Widget content = (url == null || url.isEmpty)
        ? placeholder
        : CachedNetworkImage(
            imageUrl: url,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, __) => placeholder,
            errorWidget: (_, __, ___) => placeholder,
          );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}
