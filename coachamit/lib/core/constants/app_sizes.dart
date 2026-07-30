/// Usage:
/// Centralized size constants for layout and spacing.
///
/// Responsibilities:
/// Defines reusable dimensional values across the app.
class AppSizes {
  AppSizes._();

  /// Splash logo width matching Figma (242px at iPhone SE width).
  static const double splashLogoWidth = 242;

  /// Splash logo height matching Figma (112px at iPhone SE height).
  static const double splashLogoHeight = 112;

  /// Login logo width matching Figma "trs 2" (175px).
  static const double loginLogoWidth = 175;

  /// Login logo height matching Figma "trs 2" (~81px).
  static const double loginLogoHeight = 81;

  /// Design reference width from Figma iPhone SE frame.
  static const double designWidth = 375;

  /// Login / primary button height from Figma.
  static const double buttonHeight = 48;

  /// Text input field height from Figma.
  static const double inputHeight = 46;

  /// Password visibility icon tap target from Figma.
  static const double passwordIconSize = 28;

  /// Minimum touch target size.
  static const double minTouchTarget = 48;

  /// Icon size for small icons.
  static const double iconSmall = 24;

  /// Progress indicator stroke width.
  static const double progressStrokeWidth = 2;
}
