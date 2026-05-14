import '../../core/utils/movie_text.dart';

class MovieSummary {
  final String title;
  final String year;
  final String imdbId;
  final String type;
  final String poster;

  const MovieSummary({
    required this.title,
    required this.year,
    required this.imdbId,
    required this.type,
    required this.poster,
  });

  factory MovieSummary.fromJson(Map<String, dynamic> json) {
    return MovieSummary(
      title: (json['Title'] ?? '').toString(),
      year: (json['Year'] ?? '').toString(),
      imdbId: (json['imdbID'] ?? '').toString(),
      type: (json['Type'] ?? '').toString(),
      poster: (json['Poster'] ?? '').toString(),
    );
  }

  bool get hasPoster => MovieText.hasPoster(poster);
  String get safePosterUrl => MovieText.safePosterUrl(poster);
  String get typeLabel => MovieText.typeLabel(type);
}
