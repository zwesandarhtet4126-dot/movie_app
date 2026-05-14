import 'package:flutter/material.dart';

import '../data/models/movie_summary_model.dart';
import '../core/theme/app_spacing.dart';
import 'poster_image.dart';

class MoviePosterTile extends StatelessWidget {
  final MovieSummary movie;
  final VoidCallback onTap;
  final VoidCallback? onPosterFailed;
  final double width;
  final double height;

  const MoviePosterTile({
    super.key,
    required this.movie,
    required this.onTap,
    this.onPosterFailed,
    this.width = 128,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: PosterImage(
        poster: movie.poster,
        width: width,
        height: height,
        borderRadius: BorderRadius.circular(AppSpacing.posterRadius),
        onError: onPosterFailed,
        showFallbackText: false,
      ),
    );
  }
}
