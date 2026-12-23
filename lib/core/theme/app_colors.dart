import 'package:flutter/material.dart';

/// Global monochrome color palette (white, soft gray, pure black) with subtle accents.
abstract final class AppColors {
  // Core brand monochrome tokens
  static const Color black = Color(0xFF0A0A0A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF0F0F0);

  // Typography & borders
  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF7A7A7E);
  static const Color textTertiary = Color(0xFFA0A0A5);
  static const Color border = Color(0xFFEAEAEA);

  // Semantic accents from design
  static const Color priceHighlight = Color(0xFFC94A38);
  static const Color ratingStar = Color(0xFFFACC15);
  static const Color notificationDot = Color(0xFFEF4444);

  // Swatch palette
  static const Color swatchBlack = Color(0xFF111111);
  static const Color swatchBlue = Color(0xFF5B6AF0);
  static const Color swatchLavender = Color(0xFFC5C8F5);
}
