import 'package:flutter/material.dart';

import '../core/downloaded_movie_store.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../widgets/app_action_button.dart';
import '../widgets/app_screen_shell.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_screen.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AppScreenShell(
      selectedIndex: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.pagePadding, 22, AppSpacing.pagePadding, 8),
            child: Center(child: Text('Download', style: AppTextStyles.screenTitle.copyWith(color: AppColors.text(context)))),
          ),
          _DownloadTabs(selectedIndex: _tabIndex, onChanged: (index) => setState(() => _tabIndex = index)),
          Expanded(child: _tabIndex == 0 ? const _DownloadedList() : const _DownloadingList()),
        ],
      ),
    );
  }
}

class _DownloadTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _DownloadTabs({required this.selectedIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: Row(
        children: List.generate(2, (index) {
          final labels = <String>['List Movie', 'Downloading'];
          final isSelected = selectedIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: isSelected ? AppColors.primaryRed : AppColors.border(context), width: 2),
                  ),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: isSelected ? AppColors.primaryRed : AppColors.muted(context),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DownloadedList extends StatelessWidget {
  const _DownloadedList();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<DownloadedMovieItem>>(
      valueListenable: DownloadedMoviesStore.downloadedMovies,
      builder: (context, movies, _) {
        if (movies.isEmpty) {
          return const EmptyStateView(
            icon: Icons.play_arrow_rounded,
            title: 'No videos yet',
            message: 'Let\'s find and download your favorite video',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            20,
            AppSpacing.pagePadding,
            AppSpacing.bottomContentPadding,
          ),
          itemCount: movies.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.itemGap),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return _DownloadMovieTile(
              movie: movie,
              onOpen: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailScreen(imdbId: movie.imdbId))),
              onRemove: () => DownloadedMoviesStore.remove(movie.imdbId),
            );
          },
        );
      },
    );
  }
}

class _DownloadingList extends StatelessWidget {
  const _DownloadingList();

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.downloading_rounded,
      title: 'No downloading videos',
      message: 'Active downloads will appear here',
    );
  }
}

class _DownloadMovieTile extends StatelessWidget {
  final DownloadedMovieItem movie;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  const _DownloadMovieTile({required this.movie, required this.onOpen, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.itemGap),
      decoration: BoxDecoration(color: AppColors.card(context), borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          PosterImage(poster: movie.poster, width: 112, height: 132, showFallbackText: false),
          const SizedBox(width: AppSpacing.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movie.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTextStyles.cardTitle.copyWith(color: AppColors.text(context))),
                const SizedBox(height: AppSpacing.smallGap),
                Text('${movie.genre.split(',').first.trim()} • ${movie.year}', style: AppTextStyles.caption.copyWith(color: AppColors.muted(context))),
                const SizedBox(height: AppSpacing.itemGap),
                SizedBox(width: 160, child: AppActionButton(icon: Icons.play_arrow_rounded, label: 'Watch Now', filled: true, height: 44, onTap: onOpen)),
              ],
            ),
          ),
          IconButton(icon: Icon(Icons.delete_outline, color: AppColors.muted(context)), onPressed: onRemove),
        ],
      ),
    );
  }
}
