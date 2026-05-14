import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../data/models/movie_summary_model.dart';
import 'movie_poster_tile.dart';
import 'section_header.dart';

class MovieHorizontalSection extends StatelessWidget {
  final String title;
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;
  final ValueChanged<String>? onPosterFailed;
  final String? trailingText;
  final VoidCallback? onTrailingTap;

  const MovieHorizontalSection({
    super.key,
    required this.title,
    required this.movies,
    required this.onMovieTap,
    this.onPosterFailed,
    this.trailingText = 'See all',
    this.onTrailingTap,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: SectionHeader(
            title: title,
            trailingText: trailingText,
            onTrailingTap: onTrailingTap,
          ),
        ),
        const SizedBox(height: AppSpacing.itemGap),
        SizedBox(
          height: 180,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.itemGap),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MoviePosterTile(
                movie: movie,
                onTap: () => onMovieTap(movie),
                onPosterFailed: () => onPosterFailed?.call(movie.poster),
              );
            },
          ),
        ),
      ],
    );
  }
}
