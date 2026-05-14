import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/responsive/responsive_helper.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../data/models/movie_summary_model.dart';
import '../providers/movie_provider.dart';
import '../widgets/app_screen_shell.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_widget.dart';
import '../widgets/movie_horizontal_section.dart';
import '../widgets/poster_image.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  final Set<String> _failedPosters = <String>{};

  Timer? _carouselTimer;
  int _categoryIndex = 0;
  int _carouselIndex = 0;
  bool _isCarouselAnimating = false;

  static const List<_MovieCategory> _categories = <_MovieCategory>[
    _MovieCategory('All', <String>['avengers', 'batman', 'spider man', 'harry potter', 'star wars']),
    _MovieCategory('Action', <String>['john wick', 'mission impossible', 'fast furious', 'mad max']),
    _MovieCategory('Comedy', <String>['minions', 'home alone', 'hangover', 'toy story']),
    _MovieCategory('Romance', <String>['titanic', 'notebook', 'romance', 'wedding']),
    _MovieCategory('Horror', <String>['conjuring', 'scream', 'annabelle', 'nightmare']),
    _MovieCategory('Sci-Fi', <String>['avatar', 'matrix', 'interstellar', 'dune']),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategory();
      _startCarouselTimer();
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadCategory() async {
    _failedPosters.clear();
    _carouselIndex = 0;
    _isCarouselAnimating = false;

    await context.read<MovieProvider>().loadHomeMovies(
      queries: _categories[_categoryIndex].queries,
      shuffle: true,
    );
  }

  List<MovieSummary> _visibleMovies(List<MovieSummary> movies) {
    return movies.where((movie) => movie.hasPoster && !_failedPosters.contains(movie.safePosterUrl)).toList(growable: false);
  }

  List<MovieSummary> _featured(MovieProvider provider) {
    return _visibleMovies(provider.homeFeaturedMovies).take(5).toList(growable: false);
  }

  void _startCarouselTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (!mounted || !_pageController.hasClients || _isCarouselAnimating) return;

      final visibleMovies = _featured(context.read<MovieProvider>());
      if (visibleMovies.length < 2) return;

      final current = _carouselIndex.clamp(0, visibleMovies.length - 1).toInt();
      final next = (current + 1) % visibleMovies.length;

      _isCarouselAnimating = true;
      try {
        await _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      } finally {
        if (mounted) _isCarouselAnimating = false;
      }
    });
  }

  void _markPosterFailed(String posterUrl) {
    final safeUrl = posterUrl.replaceFirst('http://', 'https://');
    if (_failedPosters.contains(safeUrl)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _failedPosters.add(safeUrl));
    });
  }

  void _openMovie(MovieSummary movie) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailScreen(imdbId: movie.imdbId)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final featured = _featured(provider);
    final popular = _visibleMovies(provider.homePopularMovies);
    final latest = _visibleMovies(provider.homeLatestMovies);
    final hasContent = featured.isNotEmpty || popular.isNotEmpty || latest.isNotEmpty;

    return AppScreenShell(
      selectedIndex: 0,
      safeTop: false,
      child: RefreshIndicator(
        onRefresh: _loadCategory,
        child: provider.isHomeLoading && !hasContent
            ? const LoadingWidget()
            : provider.homeErrorMessage != null && !hasContent
            ? ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            SizedBox(height: MediaQuery.sizeOf(context).height * 0.24),
            ErrorView(message: provider.homeErrorMessage!, onRetry: _loadCategory),
          ],
        )
            : SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.bottomContentPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FeaturedCarousel(
                    movies: featured,
                    controller: _pageController,
                    activeIndex: _carouselIndex,
                    onPageChanged: (index) => setState(() => _carouselIndex = index),
                    onMovieTap: _openMovie,
                    onPosterFailed: _markPosterFailed,
                  ),
                  const SizedBox(height: AppSpacing.pagePadding),
                  _CategorySelector(
                    categories: _categories,
                    selectedIndex: _categoryIndex,
                    onSelected: (index) {
                      setState(() => _categoryIndex = index);
                      _loadCategory();
                    },
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  MovieHorizontalSection(
                    title: 'Most Popular',
                    movies: popular,
                    onMovieTap: _openMovie,
                    onPosterFailed: _markPosterFailed,
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  MovieHorizontalSection(
                    title: 'Latest Movies',
                    movies: latest,
                    onMovieTap: _openMovie,
                    onPosterFailed: _markPosterFailed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedCarousel extends StatelessWidget {
  final List<MovieSummary> movies;
  final PageController controller;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<MovieSummary> onMovieTap;
  final ValueChanged<String> onPosterFailed;

  const _FeaturedCarousel({
    required this.movies,
    required this.controller,
    required this.activeIndex,
    required this.onPageChanged,
    required this.onMovieTap,
    required this.onPosterFailed,
  });

  @override
  Widget build(BuildContext context) {
    final height = ResponsiveHelper.heroHeight(context);
    final safeIndex = movies.isEmpty ? 0 : activeIndex.clamp(0, movies.length - 1).toInt();

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (movies.isEmpty)
            Container(color: AppColors.surface(context))
          else
            PageView.builder(
              controller: controller,
              itemCount: movies.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return GestureDetector(
                  onTap: () => onMovieTap(movie),
                  child: PosterImage(
                    poster: movie.poster,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.zero,
                    onError: () => onPosterFailed(movie.safePosterUrl),
                    showFallbackText: false,
                  ),
                );
              },
            ),
          _HeroGradient(isDark: AppColors.isDark(context)),
          if (movies.isNotEmpty)
            Positioned(
              left: AppSpacing.pagePadding,
              right: AppSpacing.pagePadding,
              bottom: AppSpacing.pagePadding,
              child: _HeroDetails(movie: movies[safeIndex], activeIndex: safeIndex, count: movies.length),
            ),
        ],
      ),
    );
  }
}

class _HeroGradient extends StatelessWidget {
  final bool isDark;

  const _HeroGradient({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? <Color>[
            AppColors.overlayShadow.withValues(alpha: 0.25),
            Colors.transparent,
            AppColors.darkBackground.withValues(alpha: 0.35),
            AppColors.darkBackground,
          ]
              : <Color>[
            Colors.transparent,
            AppColors.overlayShadow.withValues(alpha: 0.08),
            AppColors.overlayShadow.withValues(alpha: 0.36),
            AppColors.onPrimary.withValues(alpha: 0.82),
          ],
          stops: const <double>[0.0, 0.48, 0.76, 1.0],
        ),
      ),
    );
  }
}

class _HeroDetails extends StatelessWidget {
  final MovieSummary movie;
  final int activeIndex;
  final int count;

  const _HeroDetails({required this.movie, required this.activeIndex, required this.count});

  @override
  Widget build(BuildContext context) {
    final titleShadow = <Shadow>[
      Shadow(
        color: AppColors.overlayShadow.withValues(alpha: 0.55),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.movieTitle.copyWith(
            color: AppColors.onPrimary,
            shadows: titleShadow,
          ),
        ),
        const SizedBox(height: AppSpacing.itemGap),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.primaryRed,
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
              child: Text(movie.typeLabel, style: AppTextStyles.button.copyWith(color: AppColors.onPrimary)),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            Text(
              movie.year,
              style: AppTextStyles.button.copyWith(
                color: AppColors.onPrimary.withValues(alpha: 0.86),
                shadows: titleShadow,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(count, (index) {
            final isActive = index == activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isActive ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryRed : AppColors.softMuted(context),
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final List<_MovieCategory> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _CategorySelector({required this.categories, required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Text(
            'Categories',
            style: AppTextStyles.sectionTitle.copyWith(color: AppColors.text(context)),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: AppSpacing.pagePadding),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.itemGap),
            itemBuilder: (context, index) {
              final isSelected = index == selectedIndex;
              return ChoiceChip(
                selected: isSelected,
                label: Text(categories[index].label),
                onSelected: (_) => onSelected(index),
                showCheckmark: false,
                selectedColor: AppColors.primaryRed,
                backgroundColor: AppColors.surface(context),
                side: const BorderSide(color: AppColors.primaryRed),
                labelStyle: AppTextStyles.button.copyWith(
                  color: isSelected ? AppColors.onPrimary : AppColors.primaryRed,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MovieCategory {
  final String label;
  final List<String> queries;

  const _MovieCategory(this.label, this.queries);
}
