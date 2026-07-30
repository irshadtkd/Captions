/// Usage:
/// Centralized API URL and endpoint constants.
///
/// Responsibilities:
/// Stores base URLs and API path definitions.
class ApiConstants {
  ApiConstants._();

  /// Staging base URL for Coach Amit API requests.
  static const String baseUrl = 'https://coachamit-stg-api.coacha.biz';

  /// Translations endpoint path.
  ///
  /// Called as `GET /api/translations?language=<lang>`.
  static const String translations = '/api/translations';

  /// Query parameter name for the requested language code.
  static const String languageQueryParam = 'language';

  /// Default request timeout for API calls.
  static const Duration requestTimeout = Duration(seconds: 30);
}