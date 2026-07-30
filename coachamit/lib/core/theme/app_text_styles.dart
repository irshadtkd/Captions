import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Usage:
/// Centralized text style definitions.
///
/// Responsibilities:
/// Provides reusable TextStyle values for UI typography.
class AppTextStyles {
  AppTextStyles._();

  /// Welcome heading on the login screen (Figma ~23px line).
  static const TextStyle welcomeTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.black,
    height: 1.15,
  );

  /// Field label above username input.
  static const TextStyle fieldLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.black,
    height: 1.25,
  );

  /// Text typed inside input fields.
  static const TextStyle fieldInput = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.black,
    height: 1.2,
  );

  /// Placeholder text inside input fields.
  static const TextStyle fieldHint = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textHint,
    height: 1.2,
  );

  /// Forgot password link style.
  static const TextStyle link = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    height: 1.25,
  );

  /// Title style for status screens (no internet, errors).
  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.black,
    height: 1.3,
  );

  /// Body style for supporting status messages.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  /// Button label style.
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
    height: 1.2,
  );

  /// App bar / screen title style.
  static const TextStyle appBarTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.black,
  );
}
