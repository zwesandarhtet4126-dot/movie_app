import 'package:flutter/material.dart';

import '../data/models/movie_summary_model.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/movie_text.dart';
import 'poster_image.dart';

class MovieCard extends StatelessWidget {
  final MovieSummary movie;
  final VoidCallback onTap;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PosterImage(
                poster: movie.poster,
                width: double.infinity,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.cardRadius),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.itemGap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    MovieText.safe(movie.title, fallback: 'Untitled movie'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(color: AppColors.text(context)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${MovieText.safe(movie.year)} • ${MovieText.typeLabel(movie.type)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: AppColors.muted(context)),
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
