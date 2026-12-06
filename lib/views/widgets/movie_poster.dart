import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Gambar poster/backdrop dengan sudut membulat, placeholder, dan fallback.
class PosterImage extends StatelessWidget {
  final String? url;
  final double radius;
  final BoxFit fit;

  const PosterImage({
    super.key,
    required this.url,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  Widget _fallback() => Container(
    color: AppColors.surface,
    child: const Center(
      child: Icon(Icons.movie_outlined, color: AppColors.textMuted),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? _fallback()
          : CachedNetworkImage(
        imageUrl: url!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, _) => Container(color: AppColors.surface),
        errorWidget: (context, _, error) => _fallback(),
      ),
    );
  }
}