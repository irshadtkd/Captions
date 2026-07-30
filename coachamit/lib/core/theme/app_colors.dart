import 'package:flutter/material.dart';

/// Usage:
/// Centralized color palette for the application.
///
class AppColors {
  AppColors._();

  /// Primary brand teal from Coach Amit logo.
  static const Color primary = Color(0xFF00A89A);

  /// Pure white background used on splash and login.
  static const Color white = Color(0xFFFFFFFF);

  /// Primary text and logo typography color.
  static const Color black = Color(0xFF000000);

  /// Secondary / muted text color.
  static const Color textSecondary = Color(0xFF6B7280);

  /// Placeholder text inside input fields.
  static const Color textHint = Color(0xFF9CA3AF);

  /// Login input field fill matching Figma.
  static const Color inputFill = Color(0xFFF3F4F6);

  /// Login input field border matching Figma.
  static const Color inputBorder = Color(0xFFE5E7EB);

  /// Focused input border using brand teal.
  static const Color inputBorderFocused = primary;

  /// Error / failure state color.
  static const Color error = Color(0xFFDC2626);

  /// Warning color for session-related alerts.
  static const Color warning = Color(0xFFD97706);

  /// Transparent color helper.
  static const Color transparent = Color(0x00000000);
}
