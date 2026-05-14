import 'dart:async';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../data/models/movie_summary_model.dart';
import '../providers/movie_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_widget.dart';
import 'movie_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;

  final List<String> _recentSearches = <String>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MovieProvider>().loadSearchInitialContent();
    });
    _controller.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    final query = _controller.text.trim();
    _debounce?.cancel();

    if (query.isEmpty) {
      context.read<MovieProvider>().clearSearchScreen();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<MovieProvider>().loadSearchSuggestions(query);
    });
  }

  Future<void> _submitSearch([String? value]) async {
    final query = (value ?? _controller.text).trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);

    _recentSearches.removeWhere(
          (item) => item.toLowerCase() == query.toLowerCase(),
    );
    _recentSearches.insert(0, query);
    if (_recentSearches.length > 6) _recentSearches.removeLast();

    await context.read<MovieProvider>().submitSearch(query);
  }

  void _clearSearch() {
    _controller.clear();
    context.read<MovieProvider>().clearSearchScreen();
    _focusNode.requestFocus();
  }

  void _openMovie(MovieSummary movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovieDetailScreen(imdbId: movie.imdbId),
      ),
    );
  }

  void _openBottomNav(int index) {
    if (index == 1) return;
    Navigator.pushReplacementNamed(context, AppRoutes.bottomNavRoute(index));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();
    final visibleResults = _moviesWithGoodPosters(provider.searchResults);
    final showNoResult =
        provider.hasSearched && !provider.isSearchLoading && visibleResults.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background(context),
      extendBody: true,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  22,
                  18,
                  22,
                  104,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchInput(
                      controller: _controller,
                      focusNode: _focusNode,
                      onClear: _clearSearch,
                      onSubmitted: _submitSearch,
                    ),
                    const SizedBox(height: 26),
                    if (provider.isSearchLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: LoadingWidget(message: 'Searching movies...'),
                      )
                    else if (provider.searchErrorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 70),
                        child: ErrorView(
                          message: provider.searchErrorMessage!,
                          onRetry: () => _submitSearch(provider.lastSearchQuery),
                        ),
                      )
                    else if (provider.searchSuggestions.isNotEmpty &&
                          !provider.hasSearched)
                        _SuggestionList(
                          suggestions: provider.searchSuggestions,
                          onTap: (movie) => _submitSearch(movie.title),
                        )
                      else if (showNoResult)
                          const Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: EmptyStateView(
                              icon: Icons.search_off_rounded,
                              title: 'Opsss !',
                              message: 'What you are looking for is not found',
                            ),
                          )
                        else if (provider.hasSearched)
                            _ResultGrid(
                              title: 'Results for "${provider.lastSearchQuery}"',
                              movies: visibleResults,
                              onTap: _openMovie,
                            )
                          else
                            _SearchLanding(
                              recentSearches: _recentSearches,
                              onRecentTap: _submitSearch,
                              provider: provider,
                              onMovieTap: _openMovie,
                            ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 22,
              right: 22,
              bottom: 18,
              child: _SearchCompactBottomNav(onTap: _openBottomNav),
            ),
          ],
        ),
      ),
    );
  }
}

List<MovieSummary> _moviesWithGoodPosters(List<MovieSummary> movies) {
  return movies.where(_hasGoodPoster).toList(growable: false);
}

bool _hasGoodPoster(MovieSummary movie) {
  final poster = movie.poster.trim();
  return poster.isNotEmpty && poster.toUpperCase() != 'N/A';
}

String _safePosterUrl(MovieSummary movie) {
  return movie.poster.trim().replaceFirst('http://', 'https://');
}

class _SearchInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClear;
  final ValueChanged<String> onSubmitted;

  const _SearchInput({
    required this.controller,
    required this.focusNode,
    required this.onClear,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.input(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.muted(context).withValues(alpha: 0.10)),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body.copyWith(
          color: AppColors.text(context),
          fontSize: 13,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Search movies',
          hintStyle: AppTextStyles.body.copyWith(
            color: AppColors.muted(context),
            fontSize: 13,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.muted(context),
            size: 23,
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
            onPressed: onClear,
            icon: Icon(
              Icons.close_rounded,
              color: AppColors.muted(context),
              size: 22,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

class _SearchLanding extends StatelessWidget {
  final List<String> recentSearches;
  final ValueChanged<String> onRecentTap;
  final MovieProvider provider;
  final ValueChanged<MovieSummary> onMovieTap;

  const _SearchLanding({
    required this.recentSearches,
    required this.onRecentTap,
    required this.provider,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.isSearchInitialLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 80),
        child: LoadingWidget(),
      );
    }

    if (provider.searchErrorMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: ErrorView(
          message: provider.searchErrorMessage!,
          onRetry: provider.loadSearchInitialContent,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recentSearches.isNotEmpty) ...[
          _SectionTitle('Recent Searches'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: recentSearches.map((query) {
              return _RecentChip(
                query: query,
                onTap: () => onRecentTap(query),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
        ],
        _CompactMovieSection(
          title: 'Popular',
          movies: provider.searchPopular,
          onMovieTap: onMovieTap,
        ),
        const SizedBox(height: 24),
        _CompactMovieSection(
          title: 'Recommendations for you',
          movies: provider.searchRecommendations,
          onMovieTap: onMovieTap,
        ),
      ],
    );
  }
}

class _RecentChip extends StatelessWidget {
  final String query;
  final VoidCallback onTap;

  const _RecentChip({required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primaryRed.withValues(
            alpha: AppColors.isDark(context) ? 0.18 : 0.09,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              color: AppColors.primaryRed,
              size: 15,
            ),
            const SizedBox(width: 6),
            Text(
              query,
              style: AppTextStyles.button.copyWith(
                color: AppColors.primaryRed,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  final List<MovieSummary> suggestions;
  final ValueChanged<MovieSummary> onTap;

  const _SuggestionList({required this.suggestions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: suggestions.map((movie) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onTap(movie),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                color: AppColors.text(context),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ResultGrid extends StatelessWidget {
  final String title;
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onTap;

  const _ResultGrid({
    required this.title,
    required this.movies,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final count = width >= 900 ? 5 : width >= 650 ? 4 : 3;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: movies.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: count,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.66,
              ),
              itemBuilder: (context, index) {
                final movie = movies[index];
                return _CompactPoster(
                  movie: movie,
                  width: double.infinity,
                  onTap: () => onTap(movie),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _CompactMovieSection extends StatelessWidget {
  final String title;
  final List<MovieSummary> movies;
  final ValueChanged<MovieSummary> onMovieTap;

  const _CompactMovieSection({
    required this.title,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    final visibleMovies = _moviesWithGoodPosters(movies);
    if (visibleMovies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title),
        const SizedBox(height: 10),
        SizedBox(
          height: 128,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: visibleMovies.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final movie = visibleMovies[index];
              return _CompactPoster(
                movie: movie,
                width: 82,
                onTap: () => onMovieTap(movie),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: title == 'Recommendations for you' ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.sectionTitle.copyWith(
        color: AppColors.text(context),
        fontSize: 17,
        height: 1.2,
      ),
    );
  }
}

class _CompactPoster extends StatelessWidget {
  final MovieSummary movie;
  final double width;
  final VoidCallback onTap;

  const _CompactPoster({
    required this.movie,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: width,
          child: CachedNetworkImage(
            imageUrl: _safePosterUrl(movie),
            httpHeaders: const {'User-Agent': 'Mozilla/5.0'},
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.surface(context)),
            errorWidget: (_, __, ___) => Container(color: AppColors.surface(context)),
          ),
        ),
      ),
    );
  }
}

class _SearchCompactBottomNav extends StatelessWidget {
  final ValueChanged<int> onTap;

  const _SearchCompactBottomNav({required this.onTap});

  static const List<_BottomNavItem> _items = <_BottomNavItem>[
    _BottomNavItem(icon: Icons.home_outlined, activeIcon: Icons.home),
    _BottomNavItem(icon: Icons.search, activeIcon: Icons.search),
    _BottomNavItem(icon: Icons.bookmark_border, activeIcon: Icons.bookmark),
    _BottomNavItem(icon: Icons.file_download_outlined, activeIcon: Icons.file_download),
    _BottomNavItem(icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final backgroundColor = isDark
        ? AppColors.surface(context).withValues(alpha: 0.94)
        : Colors.white.withValues(alpha: 0.96);
    final inactiveColor = isDark ? Colors.white70 : AppColors.inactiveGrey;

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.muted(context).withValues(alpha: 0.10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == 1;
              final iconColor = isSelected ? AppColors.primaryRed : inactiveColor;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => onTap(index),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryRed.withValues(alpha: isDark ? 0.16 : 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: iconColor,
                        size: isSelected ? 25 : 23,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem {
  final IconData icon;
  final IconData activeIcon;

  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
  });
}
