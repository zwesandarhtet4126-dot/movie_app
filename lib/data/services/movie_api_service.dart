import 'package:dio/dio.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/error_handler.dart';
import '../models/movie_detail_model.dart';
import '../models/movie_search_result.dart';
import '../models/movie_summary_model.dart';

class MovieApiService {
  final Dio dio;

  MovieApiService(this.dio) {
    dio.options = BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    );
  }

  Future<MovieSearchResult> searchMovies({
    required String query,
    required int page,
    String? type,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) throw AppException('Please enter a movie name.');

    try {
      final params = <String, dynamic>{
        's': trimmedQuery,
        'page': page,
        if (type != null && type.trim().isNotEmpty) 'type': type.trim(),
      };

      final response = await dio.get('', queryParameters: _withApiKey(params));
      final data = _asMap(response.data);

      if (data['Response'] == 'False') {
        throw AppException(ErrorHandler.messageFromOmdbError(data['Error']?.toString()));
      }

      final rawSearch = data['Search'];
      final movies = rawSearch is List
          ? rawSearch
          .whereType<Map>()
          .map((item) => MovieSummary.fromJson(Map<String, dynamic>.from(item)))
          .toList()
          : <MovieSummary>[];

      return MovieSearchResult(
        movies: movies,
        totalResults: int.tryParse(data['totalResults']?.toString() ?? '0') ?? 0,
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw AppException(ErrorHandler.messageFromDioException(e));
    } catch (_) {
      throw AppException(ErrorHandler.generalError);
    }
  }

  Future<List<MovieSummary>> searchManyMovies({
    required List<String> queries,
    int startPage = 1,
    int pagesPerQuery = 1,
    String? type,
    bool requirePoster = true,
  }) async {
    final collected = <MovieSummary>[];
    AppException? criticalError;

    for (final query in queries) {
      final trimmedQuery = query.trim();
      if (trimmedQuery.isEmpty) continue;

      for (var page = startPage; page < startPage + pagesPerQuery; page++) {
        try {
          final result = await searchMovies(query: trimmedQuery, page: page, type: type);
          collected.addAll(result.movies);
        } on AppException catch (e) {
          if (_canIgnoreSearchError(e.message)) continue;
          criticalError = e;
          break;
        }
      }
      if (criticalError != null) break;
    }

    if (collected.isEmpty && criticalError != null) throw criticalError;

    return _uniqueMovies(requirePoster ? collected.where((movie) => movie.hasPoster) : collected);
  }

  Future<MovieDetail> getMovieDetail(String imdbId) async {
    if (imdbId.trim().isEmpty) throw AppException(ErrorHandler.movieNotFound);

    try {
      final response = await dio.get(
        '',
        queryParameters: _withApiKey({'i': imdbId.trim(), 'plot': 'full'}),
      );
      final data = _asMap(response.data);

      if (data['Response'] == 'False') {
        throw AppException(ErrorHandler.messageFromOmdbError(data['Error']?.toString()));
      }

      return MovieDetail.fromJson(data);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw AppException(ErrorHandler.messageFromDioException(e));
    } catch (_) {
      throw AppException(ErrorHandler.generalError);
    }
  }

  Map<String, dynamic> _withApiKey(Map<String, dynamic> params) {
    if (AppConstants.apiKey.trim().isEmpty) {
      throw AppException(ErrorHandler.missingApiKey);
    }

    return <String, dynamic>{...params, 'apikey': AppConstants.apiKey, 'r': 'json'};
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw AppException(ErrorHandler.generalError);
  }

  bool _canIgnoreSearchError(String message) {
    final lower = message.toLowerCase();
    return lower.contains('movie not found') || lower.contains('too many results') || lower.contains('not found');
  }

  List<MovieSummary> _uniqueMovies(Iterable<MovieSummary> movies) {
    final unique = <String, MovieSummary>{};
    for (final movie in movies) {
      if (movie.imdbId.trim().isEmpty) continue;
      unique[movie.imdbId] = movie;
    }
    return unique.values.toList();
  }
}
