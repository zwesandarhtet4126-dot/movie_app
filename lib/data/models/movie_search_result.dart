import 'movie_summary_model.dart';

class MovieSearchResult {
  final List<MovieSummary> movies;
  final int totalResults;

  MovieSearchResult({
    required this.movies,
    required this.totalResults,
  });
}
