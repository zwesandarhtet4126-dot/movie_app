import 'package:flutter/material.dart';

import '../core/saved_movie_store.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../widgets/app_action_button.dart';
import '../widgets/app_screen_shell.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_screen.dart';

class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreenShell(
      selectedIndex: 2,
      child: ValueListenableBuilder<List<SavedMovieItem>>(
        valueListenable: SavedMoviesStore.savedMovies,
        builder: (context, movies, _) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ScreenTitle(
                  showDelete: movies.isNotEmpty,
                  onDelete: SavedMoviesStore.clear,
                ),
              ),
              if (movies.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateView(
                    icon: Icons.folder_rounded,
                    title: 'Not Save',
                    message: 'Save your favorite movies and find them here anytime',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    20,
                    AppSpacing.pagePadding,
                    AppSpacing.bottomContentPadding,
                  ),
                  sliver: SliverList.separated(
                    itemCount: movies.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.itemGap),
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return _SavedMovieTile(
                        movie: movie,
                        onOpen: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MovieDetailScreen(imdbId: movie.imdbId)),
                        ),
                        onRemove: () => SavedMoviesStore.remove(movie.imdbId),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ScreenTitle extends StatelessWidget {
  final bool showDelete;
  final VoidCallback onDelete;

  const _ScreenTitle({required this.showDelete, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pagePadding, 22, AppSpacing.pagePadding, 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(child: Text('Save', style: AppTextStyles.screenTitle.copyWith(color: AppColors.text(context)))),
          if (showDelete)
            Positioned(
              right: 0,
              child: TextButton(
                onPressed: onDelete,
                child: Text('Delete', style: AppTextStyles.caption.copyWith(color: AppColors.muted(context))),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedMovieTile extends StatelessWidget {
  final SavedMovieItem movie;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  const _SavedMovieTile({required this.movie, required this.onOpen, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.itemGap),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          PosterImage(poster: movie.poster, width: 112, height: 132, showFallbackText: false),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(color: AppColors.text(context)),
                ),
                const SizedBox(height: AppSpacing.smallGap),
                Text(
                  '${movie.genre.split(',').first.trim()} • ${movie.year}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(color: AppColors.muted(context)),
                ),
                const SizedBox(height: AppSpacing.itemGap),
                SizedBox(
                  width: 160,
                  child: AppActionButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'Watch Now',
                    filled: true,
                    height: 44,
                    onTap: onOpen,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppColors.muted(context)),
            onSelected: (_) => onRemove(),
            itemBuilder: (_) => const [PopupMenuItem(value: 'remove', child: Text('Remove'))],
          ),
        ],
      ),
    );
  }
}
