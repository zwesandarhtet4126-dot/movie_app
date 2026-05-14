import 'package:dio/dio.dart';

class ErrorHandler {
  static const String noInternet = 'No internet connection.';
  static const String movieNotFound = 'Movie not found.';
  static const String generalError = 'Something went wrong. Please try again.';
  static const String timeout = 'Connection timeout. Please try again.';
  static const String missingApiKey = 'OMDb API key is missing.';
  static const String noPoster = 'No poster available.';

  const ErrorHandler._();

  static String messageFromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return timeout;
      case DioExceptionType.connectionError:
        return noInternet;
      case DioExceptionType.badResponse:
        return 'Server error. Please try again later.';
      case DioExceptionType.cancel:
        return 'Request cancelled. Please try again.';
      case DioExceptionType.badCertificate:
        return 'Secure connection failed. Please try again.';
      case DioExceptionType.unknown:
        return generalError;
    }
  }

  static String messageFromOmdbError(String? error) {
    final value = (error ?? '').trim();
    final lower = value.toLowerCase();

    if (value.isEmpty) return generalError;
    if (lower.contains('movie not found')) return movieNotFound;
    if (lower.contains('incorrect imdb id')) return movieNotFound;
    if (lower.contains('invalid api key')) return 'Invalid API key. Please check your OMDb API key.';
    if (lower.contains('api key')) return value;
    if (lower.contains('too many results')) return 'Too many results. Please use a more specific movie name.';

    return value;
  }

  static String cleanException(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    if (message.isEmpty) return generalError;
    return message;
  }
}
