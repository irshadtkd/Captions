import 'package:flutter/widgets.dart';

/// Usage:
/// Centralized padding constants.
///
/// Responsibilities:
/// Defines reusable EdgeInsets and padding values.
class AppPadding {
  AppPadding._();

  /// Extra-small padding (4).
  static const double xs = 4;

  /// Small padding (8).
  static const double sm = 8;

  /// Medium padding (16).
  static const double md = 16;

  /// Large padding (24).
  static const double lg = 24;

  /// Extra-large padding (32).
  static const double xl = 32;

  /// Standard horizontal screen padding.
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: lg,
  );

  /// Standard content padding for status messages.
  static const EdgeInsets statusContent = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );
}
