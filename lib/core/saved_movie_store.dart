import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedMovieItem {
  final String imdbId;
  final String title;
  final String year;
  final String genre;
  final String poster;
  final String type;

  const SavedMovieItem({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.genre,
    required this.poster,
    required this.type,
  });

  factory SavedMovieItem.fromJson(Map<String, dynamic> json) {
    return SavedMovieItem(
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

class SavedMoviesStore {
  SavedMoviesStore._();

  static const String _storageKey = 'saved_movies';

  static final ValueNotifier<List<SavedMovieItem>> savedMovies =
  ValueNotifier<List<SavedMovieItem>>(<SavedMovieItem>[]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);

    if (data == null || data.isEmpty) return;

    try {
      final decoded = jsonDecode(data);

      if (decoded is List) {
        savedMovies.value = decoded
            .whereType<Map>()
            .map((item) => SavedMovieItem.fromJson(Map<String, dynamic>.from(item)))
            .toList(growable: false);
      }
    } catch (_) {
      savedMovies.value = <SavedMovieItem>[];
    }
  }

  static Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(
      savedMovies.value.map((movie) => movie.toJson()).toList(),
    );

    await prefs.setString(_storageKey, data);
  }

  static bool isSaved(String imdbId) {
    return savedMovies.value.any((movie) => movie.imdbId == imdbId);
  }

  static void save(SavedMovieItem movie) {
    if (isSaved(movie.imdbId)) return;

    savedMovies.value = <SavedMovieItem>[movie, ...savedMovies.value];
    unawaited(_saveToStorage());
  }

  static void remove(String imdbId) {
    savedMovies.value = savedMovies.value
        .where((movie) => movie.imdbId != imdbId)
        .toList(growable: false);

    unawaited(_saveToStorage());
  }

  static void toggle(SavedMovieItem movie) {
    if (isSaved(movie.imdbId)) {
      remove(movie.imdbId);
    } else {
      save(movie);
    }
  }

  static void clear() {
    savedMovies.value = <SavedMovieItem>[];
    unawaited(_saveToStorage());
  }
}