import 'package:flutter/material.dart';

class ResponsiveHelper {
  const ResponsiveHelper._();

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isMobile(BuildContext context) => width(context) < 600;
  static bool isTablet(BuildContext context) => width(context) >= 600 && width(context) < 1000;
  static bool isDesktop(BuildContext context) => width(context) >= 1000;

  static int posterGridCount(double width) {
    if (width >= 1200) return 6;
    if (width >= 900) return 5;
    if (width >= 650) return 4;
    return 3;
  }

  static int movieListGridCount(double width) {
    if (width >= 1200) return 6;
    if (width >= 900) return 5;
    if (width >= 600) return 4;
    return 2;
  }

  static double maxContentWidth(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1200) return 1100;
    if (screenWidth >= 900) return 860;
    return screenWidth;
  }

  static double horizontalPadding(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 40;
    if (screenWidth >= 600) return 32;
    return 24;
  }


  static double compactHorizontalPadding(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 40;
    if (screenWidth >= 600) return 32;
    return 22;
  }

  static double homeSearchPadding(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 40;
    if (screenWidth >= 600) return 32;
    return 12;
  }

  static double detailPagePadding(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 40;
    if (screenWidth >= 600) return 32;
    return 16;
  }

  static double heroHeight(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 500;
    if (screenWidth >= 600) return 460;
    return 430;
  }

  static double detailHeroHeight(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 520;
    if (screenWidth >= 600) return 480;
    return 420;
  }

  static double horizontalPosterWidth(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 150;
    if (screenWidth >= 600) return 136;
    return 122;
  }

  static double horizontalPosterHeight(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 1000) return 220;
    if (screenWidth >= 600) return 198;
    return 178;
  }

  static double bottomNavMaxWidth(BuildContext context) {
    final screenWidth = width(context);

    if (screenWidth >= 700) return 620;
    return screenWidth - 48;
  }

  static bool useWideDetailLayout(BuildContext context) {
    return width(context) >= 700;
  }
}
