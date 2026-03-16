import 'package:flutter/material.dart';

/// Color system inspired by E-LearnUp dark-mode-first aesthetic:
/// Deep navy backgrounds, warm orange primary accent, cool periwinkle
/// secondary, soft pink tertiary. White content areas for contrast.
abstract final class AppColors {
  // ── Primary (Warm Orange) ──
  static const Color primary = Color(0xFFE8722A);
  static const Color primaryLight = Color(0xFFF59456);
  static const Color primaryDark = Color(0xFFC55A1A);

  // ── Legacy alias ──
  static const Color primaryBlue = primary;

  // ── Secondary (Periwinkle / Purple-Blue) ──
  static const Color secondary = Color(0xFF6B5CE7);
  static const Color secondaryLight = Color(0xFF8B7FF0);

  // ── Tertiary (Soft Pink / Magenta) ──
  static const Color tertiary = Color(0xFFD68FCA);
  static const Color tertiaryLight = Color(0xFFE4A8DB);

  // ── Accent (kept for backward compat) ──
  static const Color accent = primary;
  static const Color accentOrange = primary;
  static const Color accentGold = Color(0xFFF5C563);

  // ── Semantic ──
  static const Color success = Color(0xFF34D399);
  static const Color successGreen = success;
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningAmber = warning;
  static const Color error = Color(0xFFEF4444);
  static const Color errorRed = error;

  // ── Surface / Text (Light content areas) ──
  static const Color background = Color(0xFFF3F0F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLight = background;
  static const Color surfaceMuted = Color(0xFFF0ECF6);
  static const Color border = Color(0xFFE0DAE9);
  static const Color borderLight = Color(0xFFF0ECF6);

  static const Color textPrimary = Color(0xFF0D0D1F);
  static const Color textSecondary = Color(0xFF64618B);
  static const Color textMuted = Color(0xFF9694B0);

  // ── Dark mode (primary backgrounds) ──
  static const Color darkBg = Color(0xFF0D0D1F);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkBorder = Color(0xFF2A2A40);
  static const Color darkCard = Color(0xFF222236);
  static const Color darkTextSecondary = Color(0xFF8A88A8);

  // ── Card accent colors (for featured course cards) ──
  static const Color cardOrange = Color(0xFFE8722A);
  static const Color cardBlue = Color(0xFF4A6CF7);
  static const Color cardPurple = Color(0xFF6B5CE7);
  static const Color cardPink = Color(0xFFD68FCA);
  static const Color cardGreen = Color(0xFF34D399);
  static const Color cardCyan = Color(0xFF22D3EE);
  static const Color cardAmber = Color(0xFFF5C563);

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59456), Color(0xFFE8722A)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D0D1F), Color(0xFF1A1A2E)],
  );

  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B7FF0), Color(0xFF6B5CE7)],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF5C563), Color(0xFFE8722A)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF10B981)],
  );

  static const LinearGradient pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE4A8DB), Color(0xFFD68FCA)],
  );
}
