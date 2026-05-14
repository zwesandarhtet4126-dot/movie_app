import 'package:flutter/material.dart';

import '../routes/app_routes.dart';

class AppNavigation {
  const AppNavigation._();

  static void openBottomNavIndex(
      BuildContext context, {
        required int currentIndex,
        required int selectedIndex,
      }) {
    if (selectedIndex == currentIndex) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.bottomNavRoute(selectedIndex),
    );
  }
}
