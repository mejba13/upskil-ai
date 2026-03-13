import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary
  static const Color primaryBlue = Color(0xFF0052CC);
  static const Color primaryDark = Color(0xFF003380);

  // Accent
  static const Color accentOrange = Color(0xFFFF6B35);
  static const Color accentGold = Color(0xFFF5A623);

  // Semantic
  static const Color successGreen = Color(0xFF00875A);
  static const Color warningAmber = Color(0xFFFF991F);
  static const Color errorRed = Color(0xFFDE350B);

  // Surface / text (light)
  static const Color surfaceLight = Color(0xFFF4F5F9);
  static const Color textPrimary = Color(0xFF0A0A1A);
  static const Color textSecondary = Color(0xFF5A5A72);

  // Dark mode
  static const Color darkBg = Color(0xFF0A0A1A);
  static const Color darkSurface = Color(0xFF1A1A2E);
}
