import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/data/models/movie_detail_model.dart';
import 'package:movie_app/data/models/movie_search_result.dart';
import 'package:movie_app/data/models/movie_summary_model.dart';
import 'package:movie_app/data/services/movie_api_service.dart';
import 'package:movie_app/main.dart';
import 'package:movie_app/providers/app_theme_provider.dart';
import 'package:movie_app/providers/movie_provider.dart';
import 'package:movie_app/screens/search_screen.dart';
import 'package:provider/provider.dart';

class FakeMovieApiService extends MovieApiService {
  FakeMovieApiService() : super(Dio());

  final List<MovieSummary> fakeMovies = const <MovieSummary>[
    MovieSummary(
      title: 'Batman',
      year: '2008',
      imdbId: 'tt0468569',
      type: 'movie',
      poster: 'https://example.com/poster1.jpg',
    ),
    MovieSummary(
      title: 'Spider Man',
      year: '2002',
      imdbId: 'tt0145487',
      type: 'movie',
      poster: 'https://example.com/poster2.jpg',
    ),
    MovieSummary(
      title: 'Iron Man',
      year: '2008',
      imdbId: 'tt0371746',
      type: 'movie',
      poster: 'https://example.com/poster3.jpg',
    ),
    MovieSummary(
      title: 'Avengers',
      year: '2012',
      imdbId: 'tt0848228',
      type: 'movie',
      poster: 'https://example.com/poster4.jpg',
    ),
    MovieSummary(
      title: 'Superman',
      year: '1978',
      imdbId: 'tt0078346',
      type: 'movie',
      poster: 'https://example.com/poster5.jpg',
    ),
    MovieSummary(
      title: 'Joker',
      year: '2019',
      imdbId: 'tt7286456',
      type: 'movie',
      poster: 'https://example.com/poster6.jpg',
    ),
    MovieSummary(
      title: 'Interstellar',
      year: '2014',
      imdbId: 'tt0816692',
      type: 'movie',
      poster: 'https://example.com/poster7.jpg',
    ),
    MovieSummary(
      title: 'Inception',
      year: '2010',
      imdbId: 'tt1375666',
      type: 'movie',
      poster: 'https://example.com/poster8.jpg',
    ),
  ];

  @override
  Future<MovieSearchResult> searchMovies({
    required String query,
    required int page,
    String? type,
  }) async {
    return MovieSearchResult(
      movies: fakeMovies,
      totalResults: fakeMovies.length,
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
    return fakeMovies;
  }

  @override
  Future<MovieDetail> getMovieDetail(String imdbId) async {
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

Widget buildTestApp({Widget? child}) {
  final apiService = FakeMovieApiService();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => MovieProvider(apiService)),
      ChangeNotifierProvider(create: (_) => AppThemeProvider()),
    ],
    child: child ?? const MovieApp(),
  );
}

void main() {
  testWidgets('Movie app opens home screen', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Most Popular'), findsOneWidget);
    expect(find.text('Latest Movies'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('Search screen shows search input', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const MaterialApp(
          home: SearchScreen(),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search movies'), findsOneWidget);
  });

  testWidgets('Search screen can submit a movie search', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const MaterialApp(
          home: SearchScreen(),
        ),
      ),
    );

    await tester.pump();

    await tester.enterText(find.byType(TextField), 'batman');
    await tester.testTextInput.receiveAction(TextInputAction.search);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Results for "batman"'), findsOneWidget);
  });
}