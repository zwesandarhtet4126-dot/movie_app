class AppConstants {
  static const String baseUrl = 'https://www.omdbapi.com/';
  static const String apiKey = String.fromEnvironment(
    'OMDB_API_KEY',
    defaultValue: '36581ac7',
  );
}