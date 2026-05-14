import 'package:flutter/material.dart';

import '../core/navigation/app_navigation.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import 'app_bottom_nav_bar.dart';

class AppScreenShell extends StatelessWidget {
  final int selectedIndex;
  final Widget child;
  final bool showBottomNav;
  final bool safeTop;

  const AppScreenShell({
    super.key,
    required this.selectedIndex,
    required this.child,
    this.showBottomNav = true,
    this.safeTop = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      extendBody: true,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              top: safeTop,
              bottom: false,
              child: child,
            ),
            if (showBottomNav)
              Positioned(
                left: AppSpacing.pagePadding,
                right: AppSpacing.pagePadding,
                bottom: AppSpacing.bottomNavBottom,
                child: AppBottomNavBar(
                  selectedIndex: selectedIndex,
                  onTap: (index) => AppNavigation.openBottomNavIndex(
                    context,
                    currentIndex: selectedIndex,
                    selectedIndex: index,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
