import 'package:cinelog/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized typography hierarchy using Poppins (titles) and Inter (body).
/// Widgets must use [ThemeData.textTheme] or [AppTextStyles] — never raw fontSize.
class AppTextStyles {
  const AppTextStyles._();

  static bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  static void configureFonts() {
    GoogleFonts.config.allowRuntimeFetching = !_isTestEnv;
  }

  static TextStyle _display({
    required double size,
    required FontWeight weight,
    required Color color,
    double height = 1.15,
    double letterSpacing = -0.3,
  }) {
    if (_isTestEnv) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _body({
    required double size,
    required FontWeight weight,
    required Color color,
    double height = 1.45,
    double letterSpacing = 0,
  }) {
    if (_isTestEnv) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
    required Color muted,
  }) {
    configureFonts();
    return TextTheme(
      displaySmall: _display(
        size: 32,
        weight: FontWeight.w700,
        color: primary,
        letterSpacing: -0.6,
      ),
      headlineMedium: _display(
        size: 26,
        weight: FontWeight.w700,
        color: primary,
        letterSpacing: -0.5,
      ),
      headlineSmall: _display(
        size: 22,
        weight: FontWeight.w600,
        color: primary,
      ),
      titleLarge: _display(size: 19, weight: FontWeight.w600, color: primary),
      titleMedium: _display(
        size: 16,
        weight: FontWeight.w600,
        color: primary,
        letterSpacing: -0.2,
      ),
      titleSmall: _body(
        size: 14,
        weight: FontWeight.w600,
        color: primary,
        height: 1.25,
      ),
      bodyLarge: _body(
        size: 15,
        weight: FontWeight.w400,
        color: secondary,
        height: 1.55,
      ),
      bodyMedium: _body(size: 14, weight: FontWeight.w400, color: secondary),
      bodySmall: _body(
        size: 12,
        weight: FontWeight.w400,
        color: muted,
        height: 1.3,
      ),
      labelLarge: _body(
        size: 14,
        weight: FontWeight.w600,
        color: primary,
        letterSpacing: 0.2,
      ),
      labelMedium: _body(
        size: 12,
        weight: FontWeight.w600,
        color: secondary,
        letterSpacing: 0.3,
      ),
      labelSmall: _body(
        size: 11,
        weight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      ),
    );
  }
}
