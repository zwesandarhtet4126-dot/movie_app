import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DownloadedMovieItem {
  final String imdbId;
  final String title;
  final String year;
  final String genre;
  final String poster;
  final String type;

  const DownloadedMovieItem({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.genre,
    required this.poster,
    required this.type,
  });

  factory DownloadedMovieItem.fromJson(Map<String, dynamic> json) {
    return DownloadedMovieItem(
      imdbId: json['imdbId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      year: json['year']?.toString() ?? '',
      genre: json['genre']?.toString() ?? '',
      poster: json['poster']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imdbId': imdbId,
      'title': title,
      'year': year,
      'genre': genre,
      'poster': poster,
      'type': type,
    };
  }
}

class DownloadedMoviesStore {
  DownloadedMoviesStore._();

  static const String _storageKey = 'downloaded_movies';

  static final ValueNotifier<List<DownloadedMovieItem>> downloadedMovies =
  ValueNotifier<List<DownloadedMovieItem>>(<DownloadedMovieItem>[]);

  static final ValueNotifier<List<DownloadedMovieItem>> downloadingMovies =
  ValueNotifier<List<DownloadedMovieItem>>(<DownloadedMovieItem>[]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null || data.isEmpty) return;

    try {
      final decoded = jsonDecode(data);

      if (decoded is List) {
        downloadedMovies.value = decoded
            .whereType<Map>()
            .map((item) => DownloadedMovieItem.fromJson(Map<String, dynamic>.from(item)))
            .toList(growable: false);
      }
    } catch (_) {
      downloadedMovies.value = <DownloadedMovieItem>[];
    }
  }

  static Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(
      downloadedMovies.value.map((movie) => movie.toJson()).toList(),
    );

    await prefs.setString(_storageKey, data);
  }

  static bool isDownloaded(String imdbId) {
    return downloadedMovies.value.any((movie) => movie.imdbId == imdbId);
  }

  static bool isDownloading(String imdbId) {
    return downloadingMovies.value.any((movie) => movie.imdbId == imdbId);
  }

  static void add(DownloadedMovieItem movie) {
    if (isDownloaded(movie.imdbId)) return;

    downloadedMovies.value = <DownloadedMovieItem>[
      movie,
      ...downloadedMovies.value,
    ];

    unawaited(_saveToStorage());
  }

  static void remove(String imdbId) {
    downloadedMovies.value = downloadedMovies.value
        .where((movie) => movie.imdbId != imdbId)
        .toList(growable: false);

    unawaited(_saveToStorage());
  }

  static void toggle(DownloadedMovieItem movie) {
    if (isDownloaded(movie.imdbId)) {
      remove(movie.imdbId);
    } else {
      add(movie);
    }
  }

  static void clearDownloaded() {
    downloadedMovies.value = <DownloadedMovieItem>[];
    unawaited(_saveToStorage());
  }

  static void clearDownloading() {
    downloadingMovies.value = <DownloadedMovieItem>[];
  }
}