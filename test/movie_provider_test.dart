import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/core/errors/app_exception.dart';
import 'package:movie_app/data/models/movie_detail_model.dart';
import 'package:movie_app/data/models/movie_search_result.dart';
import 'package:movie_app/data/models/movie_summary_model.dart';
import 'package:movie_app/data/services/movie_api_service.dart';
import 'package:movie_app/providers/movie_provider.dart';

class FakeMovieApiService extends MovieApiService {
  FakeMovieApiService({
    this.shouldThrow = false,
    this.movies = const <MovieSummary>[],
  }) : super(Dio());

  final bool shouldThrow;
  final List<MovieSummary> movies;

  int searchCallCount = 0;

  @override
  Future<MovieSearchResult> searchMovies({
    required String query,
    required int page,
    String? type,
  }) async {
    searchCallCount++;

    if (shouldThrow) {
      throw AppException('Test error message');
    }

    return MovieSearchResult(
      movies: movies,
      totalResults: movies.length,
    );
  }

  @override
  Future<List<MovieSummary>> searchManyMovies({
    required List<String> queries,
    int startPage = 1,
    int pagesPerQuery = 1,
    String? type,
    bool requirePoster = true,
  }) async {
    return movies;
  }

  @override
  Future<MovieDetail> getMovieDetail(String imdbId) async {
    if (shouldThrow) {
      throw AppException('Detail error message');
    }

    return MovieDetail(
      title: 'Batman',
      year: '2008',
      rated: 'PG-13',
      released: '18 Jul 2008',
      runtime: '152 min',
      genre: 'Action',
      director: 'Christopher Nolan',
      actors: 'Christian Bale',
      plot: 'A superhero movie.',
      poster: 'https://example.com/poster.jpg',
      imdbRating: '9.0',
      boxOffice: '\$1,000,000',
    );
  }
}

const MovieSummary testMovie = MovieSummary(
  title: 'Batman',
  year: '2008',
  imdbId: 'tt0468569',
  type: 'movie',
  poster: 'https://example.com/poster.jpg',
);

void main() {
  group('MovieProvider', () {
    test('searchMovies returns movie list successfully', () async {
      final apiService = FakeMovieApiService(
        movies: <MovieSummary>[testMovie],
      );

      final provider = MovieProvider(apiService);

      await provider.searchMovies('batman');

      expect(provider.isLoading, false);
      expect(provider.movies.length, 1);
      expect(provider.movies.first.title, 'Batman');
      expect(provider.errorMessage, null);
    });

    test('searchMovies shows error when query is empty', () async {
      final apiService = FakeMovieApiService();
      final provider = MovieProvider(apiService);

      await provider.searchMovies('');

      expect(provider.errorMessage, 'Please enter a movie name.');
      expect(apiService.searchCallCount, 0);
    });

    test('searchMovies handles API error correctly', () async {
      final apiService = FakeMovieApiService(shouldThrow: true);
      final provider = MovieProvider(apiService);

      await provider.searchMovies('batman');

      expect(provider.isLoading, false);
      expect(provider.errorMessage, 'Test error message');
      expect(provider.movies, isEmpty);
    });

    test('getMovieDetail returns selected movie detail successfully', () async {
      final apiService = FakeMovieApiService();
      final provider = MovieProvider(apiService);

      await provider.getMovieDetail('tt0468569');

      expect(provider.isDetailLoading, false);
      expect(provider.selectedMovie, isNotNull);
      expect(provider.selectedMovie!.title, 'Batman');
      expect(provider.errorMessage, null);
    });
  });
}