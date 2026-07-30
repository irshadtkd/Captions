import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// Usage:
/// Application ThemeData configuration.
///
/// Responsibilities:
/// Builds light and dark themes for MaterialApp.
class AppTheme {
  AppTheme._();

  /// Returns the light theme used by the app.
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.black,
        error: AppColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.appBarTitle,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          textStyle: AppTextStyles.button,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textTheme: const TextTheme(
        titleMedium: AppTextStyles.titleMedium,
        bodyMedium: AppTextStyles.bodyMedium,
      ),
    );
  }

  /// Returns the [MaterialApp] title string.
  static String get appTitle => "Coacah Todo";
}
