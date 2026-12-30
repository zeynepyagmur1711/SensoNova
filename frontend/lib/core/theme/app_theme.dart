import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Application Material 3 themes derived from Figma tokens.
abstract final class AppTheme {
  static final ThemeData _base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Noto Sans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gradientStart,
      brightness: Brightness.light,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.background,
    cardColor: AppColors.surface,
    dividerColor: AppColors.cardBorder,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.gradientStart,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        borderSide: const BorderSide(color: AppColors.gradientStart, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gradientStart,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gradientStart,
        side: const BorderSide(color: AppColors.cardBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.md),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );

  static ThemeData get light => _base;

  static ThemeData get dark => _base.copyWith(
        brightness: Brightness.dark,
        colorScheme: _base.colorScheme.copyWith(brightness: Brightness.dark),
      );
}

/// Figma-design border-radius tokens.
abstract final class AppBorderRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 9999;
}

/// Figma-design shadow tokens.
abstract final class AppShadows {
  static final BoxShadow sm = BoxShadow(
    color: AppColors.gradientStart.withValues(alpha: 0.06),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );

  static final BoxShadow md = BoxShadow(
    color: AppColors.gradientStart.withValues(alpha: 0.10),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );

  static final BoxShadow lg = BoxShadow(
    color: AppColors.gradientStart.withValues(alpha: 0.15),
    blurRadius: 18,
    offset: const Offset(0, 6),
  );

  static final BoxShadow cta = BoxShadow(
    color: AppColors.gradientStart.withValues(alpha: 0.25),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );

  static final BoxShadow card = BoxShadow(
    color: AppColors.textPrimary.withValues(alpha: 0.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}
