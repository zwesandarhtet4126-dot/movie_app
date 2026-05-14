import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/errors/error_handler.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/movie_text.dart';

class PosterImage extends StatelessWidget {
  final String poster;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onError;
  final bool showFallbackText;

  const PosterImage({
    super.key,
    required this.poster,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.onError,
    this.showFallbackText = true,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.posterRadius);
    final hasPoster = MovieText.hasPoster(poster);

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: hasPoster
            ? CachedNetworkImage(
          imageUrl: MovieText.safePosterUrl(poster),
          httpHeaders: const {'User-Agent': 'Mozilla/5.0'},
          fit: fit,
          placeholder: (_, __) => _PosterPlaceholder(showText: false),
          errorWidget: (_, __, ___) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              onError?.call();
            });
            return _PosterPlaceholder(showText: showFallbackText);
          },
        )
            : _PosterPlaceholder(showText: showFallbackText),
      ),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  final bool showText;

  const _PosterPlaceholder({required this.showText});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.isDark(context) ? AppColors.darkSurface : AppColors.noPosterBackground,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: showText
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.movie_creation_outlined, color: AppColors.primaryRed, size: 56),
          const SizedBox(height: AppSpacing.itemGap),
          Text(
            ErrorHandler.noPoster,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.muted(context)),
          ),
        ],
      )
          : const Center(
        child: CircularProgressIndicator(color: AppColors.primaryRed, strokeWidth: 2),
      ),
    );
  }
}
