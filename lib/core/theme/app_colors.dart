import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color primaryRed = Color(0xFFE50914);
  static const Color onPrimary = Colors.white;
  static const Color overlayShadow = Colors.black;
  static const Color ratingBackground = Color(0xFFFFF0F1);

  static const Color lightBackground = Colors.white;
  static const Color lightSurface = Color(0xFFF7F7FA);
  static const Color lightInput = Color(0xFFF3F3F6);
  static const Color lightBorder = Color(0xFFEFEFEF);
  static const Color lightCard = Color(0xFFF8F8FA);

  static const Color darkBackground = Color(0xFF08031D);
  static const Color darkSurface = Color(0xFF151024);
  static const Color darkInput = Color(0xFF201A32);
  static const Color darkBorder = Color(0xFF241D3A);
  static const Color darkCard = Color(0xFF1C172B);

  static const Color textBlack = Color(0xFF111111);
  static const Color inactiveGrey = Color(0xFFB7B7B7);
  static const Color noPosterBackground = Color(0xFFF4F4F6);

  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color background(BuildContext context) {
    return isDark(context) ? darkBackground : lightBackground;
  }

  static Color surface(BuildContext context) {
    return isDark(context) ? darkSurface : lightSurface;
  }

  static Color card(BuildContext context) {
    return isDark(context) ? darkCard : lightCard;
  }

  static Color input(BuildContext context) {
    return isDark(context) ? darkInput : lightInput;
  }

  static Color border(BuildContext context) {
    return isDark(context) ? darkBorder : lightBorder;
  }

  static Color text(BuildContext context) {
    return isDark(context) ? Colors.white : textBlack;
  }

  static Color muted(BuildContext context) {
    return isDark(context) ? Colors.white70 : Colors.black54;
  }

  static Color softMuted(BuildContext context) {
    return isDark(context) ? Colors.white54 : Colors.black38;
  }

  static Color overlayBackground(BuildContext context) {
    return isDark(context) ? darkBackground : lightBackground;
  }
}
