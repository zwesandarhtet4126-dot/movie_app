class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String search = '/search';
  static const String myList = '/my-list';
  static const String download = '/download';
  static const String profile = '/profile';

  static const List<String> bottomNavRoutes = <String>[
    home,
    search,
    myList,
    download,
    profile,
  ];

  static String bottomNavRoute(int index) {
    if (index < 0 || index >= bottomNavRoutes.length) return home;
    return bottomNavRoutes[index];
  }
}
