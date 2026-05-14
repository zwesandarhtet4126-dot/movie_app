import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/downloaded_movie_store.dart';
import '../core/errors/error_handler.dart';
import '../core/saved_movie_store.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/movie_text.dart';
import '../data/models/movie_detail_model.dart';
import '../providers/movie_provider.dart';
import '../widgets/app_action_button.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_widget.dart';
import '../widgets/meta_pill.dart';
import '../widgets/poster_image.dart';
import '../widgets/section_header.dart';

class MovieDetailScreen extends StatefulWidget {
  final String imdbId;

  const MovieDetailScreen({
    super.key,
    required this.imdbId,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieProvider>().getMovieDetail(widget.imdbId);
    });
  }

  void _toggleSave(MovieDetail movie) {
    SavedMoviesStore.toggle(
      SavedMovieItem(
        imdbId: widget.imdbId,
        title: movie.title,
        year: movie.year,
        genre: movie.genre,
        poster: movie.poster,
        type: MovieText.firstGenre(movie.genre),
      ),
    );
    setState(() {});
  }

  void _toggleDownload(MovieDetail movie) {
    DownloadedMoviesStore.toggle(
      DownloadedMovieItem(
        imdbId: widget.imdbId,
        title: movie.title,
        year: movie.year,
        genre: movie.genre,
        poster: movie.poster,
        type: MovieText.firstGenre(movie.genre),
      ),
    );
    setState(() {});
  }

  void _showWatchMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Watch feature will be added soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final movie = provider.selectedMovie;

    return Scaffold(
      backgroundColor: AppColors.background(context),
      extendBody: true,
      body: Builder(
        builder: (context) {
          if (provider.isDetailLoading) {
            return const LoadingWidget(message: 'Loading movie details...');
          }

          if (provider.errorMessage != null && movie == null) {
            return ErrorView(
              message: provider.errorMessage!,
              onRetry: () => provider.getMovieDetail(widget.imdbId),
            );
          }

          if (movie == null) {
            return ErrorView(
              message: ErrorHandler.movieNotFound,
              onRetry: () => provider.getMovieDetail(widget.imdbId),
            );
          }

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _DetailHero(
                      movie: movie,
                      onBack: () => Navigator.pop(context),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pagePadding,
                        18,
                        AppSpacing.pagePadding,
                        120,
                      ),
                      child: _DetailContent(
                        movie: movie,
                        isSaved: SavedMoviesStore.isSaved(widget.imdbId),
                        isDownloaded: DownloadedMoviesStore.isDownloaded(widget.imdbId),
                        onSave: () => _toggleSave(movie),
                        onDownload: () => _toggleDownload(movie),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: AppSpacing.pagePadding,
                right: AppSpacing.pagePadding,
                bottom: AppSpacing.bottomNavBottom,
                child: SafeArea(
                  top: false,
                  child: AppActionButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'Watch Now',
                    filled: true,
                    height: 64,
                    onTap: _showWatchMessage,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailHero extends StatelessWidget {
  final MovieDetail movie;
  final VoidCallback onBack;

  const _DetailHero({required this.movie, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 410,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PosterImage(
            poster: movie.poster,
            borderRadius: BorderRadius.zero,
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.overlayShadow.withValues(alpha: 0.05),
                  Colors.transparent,
                  AppColors.background(context).withValues(alpha: 0.10),
                  AppColors.background(context),
                ],
                stops: const <double>[0.0, 0.48, 0.76, 1.0],
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.pagePadding,
            top: MediaQuery.paddingOf(context).top + AppSpacing.itemGap,
            child: _CircleBackButton(onTap: onBack),
          ),
        ],
      ),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background(context).withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 8,
      shadowColor: AppColors.overlayShadow.withValues(alpha: 0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          height: AppSpacing.iconButtonSize,
          width: AppSpacing.iconButtonSize,
          child: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text(context), size: 21),
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final MovieDetail movie;
  final bool isSaved;
  final bool isDownloaded;
  final VoidCallback onSave;
  final VoidCallback onDownload;

  const _DetailContent({
    required this.movie,
    required this.isSaved,
    required this.isDownloaded,
    required this.onSave,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final firstGenre = MovieText.firstGenre(movie.genre, fallback: 'Movie');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          MovieText.safe(movie.title, fallback: 'Untitled movie'),
          style: AppTextStyles.compactMovieTitle.copyWith(color: AppColors.text(context)),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: AppSpacing.itemGap,
          runSpacing: AppSpacing.itemGap,
          children: [
            MetaPill(text: firstGenre, isPrimary: true),
            MetaPill(text: MovieText.safe(movie.year)),
            if (MovieText.safe(movie.runtime) != '-') MetaPill(text: MovieText.safe(movie.runtime)),
            if (MovieText.safe(movie.rated) != '-') MetaPill(text: MovieText.safe(movie.rated)),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            _RatingCard(rating: movie.imdbRating),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: AppActionButton(
                icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                label: isSaved ? 'Saved' : 'Save',
                isActive: isSaved,
                height: 56,
                onTap: onSave,
              ),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: AppActionButton(
                icon: isDownloaded ? Icons.download_done_rounded : Icons.download_outlined,
                label: isDownloaded ? 'Done' : 'Download',
                isActive: isDownloaded,
                height: 56,
                onTap: onDownload,
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const SectionHeader(title: 'Storyline', trailingText: null),
        const SizedBox(height: AppSpacing.smallGap),
        Text(
          MovieText.safe(movie.plot, fallback: 'No plot summary available.'),
          style: AppTextStyles.body.copyWith(color: AppColors.muted(context)),
        ),
        const SizedBox(height: 30),
        const SectionHeader(title: 'Movie Info', trailingText: null),
        const SizedBox(height: 14),
        _InfoCard(
          children: [
            _InfoRow(label: 'Director', value: movie.director),
            _InfoRow(label: 'Actors', value: movie.actors),
            _InfoRow(label: 'Released', value: movie.released),
            _InfoRow(label: 'Genre', value: movie.genre),
            _InfoRow(label: 'Box Office', value: movie.boxOffice),
          ],
        ),
      ],
    );
  }
}

class _RatingCard extends StatelessWidget {
  final String rating;

  const _RatingCard({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.ratingBackground,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: AppColors.primaryRed, size: 23),
          const SizedBox(width: 6),
          Text(
            MovieText.safe(rating),
            style: AppTextStyles.button.copyWith(color: AppColors.textBlack, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(color: AppColors.muted(context)),
            ),
          ),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Text(
              MovieText.safe(value),
              style: AppTextStyles.caption.copyWith(color: AppColors.text(context), fontWeight: FontWeight.w800, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
