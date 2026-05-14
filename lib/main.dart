import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_colors.dart';
import 'data/services/movie_api_service.dart';
import 'providers/app_theme_provider.dart';
import 'providers/movie_provider.dart';
import 'screens/download_screen.dart';
import 'screens/home_screen.dart';
import 'screens/my_list_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'core/downloaded_movie_store.dart';
import 'core/saved_movie_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SavedMoviesStore.load();
  await DownloadedMoviesStore.load();

  final movieApiService = MovieApiService(Dio());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieProvider(movieApiService)),
        ChangeNotifierProvider(create: (_) => AppThemeProvider()),
      ],
      child: const MovieApp(),
    ),
  );
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppThemeProvider>().themeMode;

    return MaterialApp(
      title: 'Movie App',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      initialRoute: AppRoutes.home,
      routes: <String, WidgetBuilder>{
        AppRoutes.home: _homeBuilder,
        AppRoutes.search: _searchBuilder,
        AppRoutes.myList: _myListBuilder,
        AppRoutes.download: _downloadBuilder,
        AppRoutes.profile: _profileBuilder,
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryRed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      fontFamily: 'Roboto',
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(backgroundColor: AppColors.primaryRed),
      ),
    );
  }

  static Widget _homeBuilder(BuildContext context) => const HomeScreen();
  static Widget _searchBuilder(BuildContext context) => const SearchScreen();
  static Widget _myListBuilder(BuildContext context) => const MyListScreen();
  static Widget _downloadBuilder(BuildContext context) => const DownloadScreen();
  static Widget _profileBuilder(BuildContext context) => const ProfileScreen();
}
