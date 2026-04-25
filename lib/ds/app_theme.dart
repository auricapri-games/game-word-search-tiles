import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Builds the global Material 3 ThemeData using the natureza_tropical
/// palette and Google Fonts (Bungee for display, Inter for body).
class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.secondary,
      onSecondary: AppColors.background,
      tertiary: AppColors.accent,
      onTertiary: AppColors.text,
      error: AppColors.accent,
      onError: AppColors.text,
      surface: AppColors.background,
      onSurface: AppColors.text,
      surfaceContainerHigh: AppColors.backgroundAlt,
      surfaceContainerHighest: const Color(0xFF0E5236),
      onSurfaceVariant: const Color(0xFFC9E4D2),
      outline: const Color(0xFF1F8A5A),
      outlineVariant: const Color(0xFF134B33),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.bungee(
          fontSize: 38,
          color: AppColors.secondary,
          letterSpacing: 1.2,
        ),
        displayMedium: GoogleFonts.bungee(
          fontSize: 28,
          color: AppColors.text,
          letterSpacing: 0.8,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
        ),
        titleMedium: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.text,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: AppColors.text,
        ),
      ),
    );
  }
}
