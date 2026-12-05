import 'package:flutter/material.dart';

/// Centralized color palette for CineLog streaming UI.
/// Widgets must reference [AppColors] or [ColorScheme] — never raw hex literals.
class AppColors {
  const AppColors._();

  // Core dark streaming surfaces
  static const Color background = Color(0xFF0E0E12);
  static const Color surface = Color(0xFF1A1A22);
  static const Color surfaceElevated = Color(0xFF242430);
  static const Color border = Color(0xFF2E2E3D);
  static const Color shimmerBase = Color(0xFF1A1A22);
  static const Color shimmerHighlight = Color(0xFF2C2C3A);

  // Primary & semantic accents
  static const Color accent = Color(0xFFF5C518);
  static const Color accentForeground = Color(0xFF121007);
  static const Color accentMuted = Color(0x33F5C518);
  static const Color cinemaRed = Color(0xFFE50914);
  static const Color cinemaRedMuted = Color(0x2EE50914);
  static const Color emerald = Color(0xFF2ECC71);
  static const Color infoBlue = Color(0xFF4DA3FF);

  // Typography hierarchy (dark)
  static const Color textPrimary = Color(0xFFF5F5F8);
  static const Color textSecondary = Color(0xB3FFFFFF); // ~70% white
  static const Color textMuted = Color(0x99FFFFFF); // ~60% white

  // Glass & scrim overlays
  static const Color glassFill = Color(0xCC16161E);
  static const Color glassBorder = Color(0x29FFFFFF);
  static const Color badgeScrim = Color(0xD90E0E12);
  static const Color transparent = Colors.transparent;
  static const Color shadowDark = Color(0x80000000);

  // Gradients
  static const List<Color> heroBackdropGradient = <Color>[
    Color(0x000E0E12),
    Color(0x660E0E12),
    Color(0xEB0E0E12),
    Color(0xFF0E0E12),
  ];

  static const List<Color> topScrimGradient = <Color>[
    Color(0xB30E0E12),
    Color(0x000E0E12),
  ];

  // Light fallback surfaces (for Settings light-mode toggle)
  static const Color lightBackground = Color(0xFFF5F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEBEDF5);
  static const Color lightBorder = Color(0xFFD9DCE8);
  static const Color lightAccent = Color(0xFFC99700);
  static const Color lightAccentMuted = Color(0xFFFFF3CC);
  static const Color lightRedMuted = Color(0xFFFFE5E7);
  static const Color lightTextPrimary = Color(0xFF12131A);
  static const Color lightTextSecondary = Color(0xFF555869);
}
