import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.surface,
    colorScheme: const ColorScheme.light(
      primary: AppColors.brand,
      onPrimary: AppColors.surface,
      secondary: AppColors.brandDark,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      outline: AppColors.divider,
      error: Color(0xFFDC3545),
      onError: AppColors.surface,
    ),
    dividerColor: AppColors.divider,
    textTheme: TextTheme(
      displayLarge: AppText.pageTitle,
      headlineMedium: AppText.sectionHeader,
      headlineSmall: AppText.subheader,
      bodyLarge: AppText.body,
      bodyMedium: AppText.secondary,
      labelLarge: AppText.button.copyWith(
        color: AppColors.surface,
        fontWeight: FontWeight.w700,
      ),
      bodySmall: AppText.caption,
      labelSmall: AppText.eyebrow,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.surface,
        textStyle: AppText.button.copyWith(
          color: AppColors.surface,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.brand,
        textStyle: AppText.button.copyWith(
          color: AppColors.brand,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.brand, width: 1.5),
      ),
      hintStyle: AppText.secondary.copyWith(color: AppColors.inkMuted),
    ),
  );
}
