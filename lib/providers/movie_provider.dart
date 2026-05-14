import 'dart:math';

import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/error_handler.dart';
import '../data/models/movie_detail_model.dart';
import '../data/models/movie_summary_model.dart';
import '../data/services/movie_api_service.dart';

class MovieProvider extends ChangeNotifier {
  final MovieApiService apiService;

  MovieProvider(this.apiService);

  final Random _random = Random();

  final List<MovieSummary> _movies = <MovieSummary>[];
  List<MovieSummary> get movies => List.unmodifiable(_movies);

  MovieDetail? selectedMovie;

  bool isLoading = false;
  bool isLoadingMore = false;
  bool isDetailLoading = false;
  String? errorMessage;

  String _currentQuery = '';
  int _page = 1;
  int _totalResults = 0;
  bool get hasMore => _movies.length < _totalResults;

  bool isHomeLoading = false;
  String? homeErrorMessage;
  List<MovieSummary> homeFeaturedMovies = <MovieSummary>[];
  List<MovieSummary> homePopularMovies = <MovieSummary>[];
  List<MovieSummary> homeLatestMovies = <MovieSummary>[];

  bool isSearchInitialLoading = false;
  bool isSuggestionLoading = false;
  bool isSearchLoading = false;
  bool hasSearched = false;
  String lastSearchQuery = '';
  String? searchErrorMessage;
  List<MovieSummary> searchSuggestions = <MovieSummary>[];
  List<MovieSummary> searchResults = <MovieSummary>[];
  List<MovieSummary> searchPopular = <MovieSummary>[];
  List<MovieSummary> searchRecommendations = <MovieSummary>[];

  Future<void> searchMovies(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      errorMessage = 'Please enter a movie name.';
      notifyListeners();
      return;
    }

    _currentQuery = trimmedQuery;
    _page = 1;
    _totalResults = 0;
    _movies.clear();
    errorMessage = null;
    isLoading = true;
    notifyListeners();

    try {
      final result = await apiService.searchMovies(query: _currentQuery, page: _page);
      _movies.addAll(result.movies.where((movie) => movie.hasPoster));
      _totalResults = result.totalResults;
      if (_movies.isEmpty) errorMessage = ErrorHandler.movieNotFound;
    } on AppException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = ErrorHandler.cleanException(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMovies() async {
    if (isLoadingMore || !hasMore || _currentQuery.isEmpty) return;

    isLoadingMore = true;
    errorMessage = null;
    _page++;
    notifyListeners();

    try {
      final result = await apiService.searchMovies(query: _currentQuery, page: _page);
      _movies.addAll(result.movies.where((movie) => movie.hasPoster));
      _totalResults = result.totalResults;
    } on AppException catch (e) {
      _page--;
      errorMessage = e.message;
    } catch (e) {
      _page--;
      errorMessage = ErrorHandler.cleanException(e);
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> getMovieDetail(String imdbId) async {
    selectedMovie = null;
    errorMessage = null;
    isDetailLoading = true;
    notifyListeners();

    try {
      selectedMovie = await apiService.getMovieDetail(imdbId);
    } on AppException catch (e) {
      errorMessage = e.message;
    } catch (e) {
      errorMessage = ErrorHandler.cleanException(e);
    } finally {
      isDetailLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHomeMovies({
    required List<String> queries,
    bool shuffle = true,
  }) async {
    final cleanedQueries = queries.map((query) => query.trim()).where((query) => query.isNotEmpty).toList();

    if (cleanedQueries.isEmpty) {
      homeErrorMessage = ErrorHandler.movieNotFound;
      notifyListeners();
      return;
    }

    isHomeLoading = true;
    homeErrorMessage = null;
    homeFeaturedMovies = <MovieSummary>[];
    homePopularMovies = <MovieSummary>[];
    homeLatestMovies = <MovieSummary>[];
    notifyListeners();

    try {
      final firstPageMovies = await apiService.searchManyMovies(
        queries: cleanedQueries,
        startPage: 1,
        pagesPerQuery: 1,
        requirePoster: true,
      );
      final secondPageMovies = await apiService.searchManyMovies(
        queries: cleanedQueries.take(3).toList(),
        startPage: 2,
        pagesPerQuery: 1,
        requirePoster: true,
      );

      final allMovies = _uniqueMovies(<MovieSummary>[...firstPageMovies, ...secondPageMovies]);
      if (shuffle) allMovies.shuffle(_random);

      homeFeaturedMovies = allMovies.take(14).toList();
      homePopularMovies = allMovies.skip(5).take(14).toList();
      homeLatestMovies = secondPageMovies.isNotEmpty ? secondPageMovies.take(14).toList() : allMovies.reversed.take(14).toList();
      homeErrorMessage = allMovies.isEmpty ? ErrorHandler.movieNotFound : null;
    } on AppException catch (e) {
      homeErrorMessage = e.message;
    } catch (e) {
      homeErrorMessage = ErrorHandler.cleanException(e);
    } finally {
      isHomeLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSearchInitialContent() async {
    if (isSearchInitialLoading || searchPopular.isNotEmpty || searchRecommendations.isNotEmpty) return;

    isSearchInitialLoading = true;
    searchErrorMessage = null;
    notifyListeners();

    try {
      final popular = await apiService.searchManyMovies(
        queries: const <String>['marvel', 'action', 'captain'],
        requirePoster: true,
      );
      final recommendations = await apiService.searchManyMovies(
        queries: const <String>['batman', 'avengers', 'spider man'],
        requirePoster: true,
      );
      searchPopular = popular.take(12).toList();
      searchRecommendations = recommendations.take(12).toList();
    } on AppException catch (e) {
      searchErrorMessage = e.message;
    } catch (e) {
      searchErrorMessage = ErrorHandler.cleanException(e);
    } finally {
      isSearchInitialLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSearchSuggestions(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      searchSuggestions = <MovieSummary>[];
      notifyListeners();
      return;
    }

    isSuggestionLoading = true;
    searchErrorMessage = null;
    notifyListeners();

    try {
      final movies = await apiService.searchManyMovies(
        queries: <String>[trimmedQuery],
        requirePoster: true,
      );
      searchSuggestions = movies.take(6).toList();
    } on AppException catch (e) {
      if (_isNotFoundMessage(e.message)) {
        searchSuggestions = <MovieSummary>[];
      } else {
        searchErrorMessage = e.message;
      }
    } catch (e) {
      searchErrorMessage = ErrorHandler.cleanException(e);
    } finally {
      isSuggestionLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitSearch(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return;

    isSearchLoading = true;
    hasSearched = true;
    lastSearchQuery = trimmedQuery;
    searchErrorMessage = null;
    searchSuggestions = <MovieSummary>[];
    searchResults = <MovieSummary>[];
    notifyListeners();

    try {
      final movies = await apiService.searchManyMovies(
        queries: <String>[trimmedQuery],
        pagesPerQuery: 2,
        requirePoster: true,
      );
      searchResults = movies;
    } on AppException catch (e) {
      if (_isNotFoundMessage(e.message)) {
        searchResults = <MovieSummary>[];
      } else {
        searchErrorMessage = e.message;
      }
    } catch (e) {
      searchErrorMessage = ErrorHandler.cleanException(e);
    } finally {
      isSearchLoading = false;
      notifyListeners();
    }
  }

  void clearSearchScreen() {
    hasSearched = false;
    lastSearchQuery = '';
    searchErrorMessage = null;
    searchSuggestions = <MovieSummary>[];
    searchResults = <MovieSummary>[];
    notifyListeners();
  }

  List<MovieSummary> _uniqueMovies(Iterable<MovieSummary> movies) {
    final unique = <String, MovieSummary>{};
    for (final movie in movies) {
      if (movie.imdbId.trim().isEmpty || !movie.hasPoster) continue;
      unique[movie.imdbId] = movie;
    }
    return unique.values.toList();
  }

  bool _isNotFoundMessage(String message) => message.toLowerCase().contains('not found');
}
