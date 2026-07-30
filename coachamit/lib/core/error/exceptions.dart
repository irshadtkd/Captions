/// Usage:
/// Data-layer exception types thrown by datasources.
///
/// Responsibilities:
/// Encapsulates network, parsing, and server exceptions.
class AppException implements Exception {
  /// Creates an [AppException] with the given [message].
  const AppException(this.message);

  /// Technical description of the exception.
  final String message;

  @override
  String toString() => 'AppException: $message';
}

/// Usage:
/// Thrown when the device has no network connectivity.
class NoInternetException extends AppException {
  /// Creates a [NoInternetException].
  const NoInternetException([super.message = 'No internet connection']);
}

/// Usage:
/// Thrown when a request times out.
class RequestTimeoutException extends AppException {
  /// Creates a [RequestTimeoutException].
  const RequestTimeoutException([super.message = 'Request timed out']);
}

/// Usage:
/// Thrown for HTTP 401 responses.
class UnauthorizedException extends AppException {
  /// Creates an [UnauthorizedException].
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// Usage:
/// Thrown for HTTP 403 responses.
class ForbiddenException extends AppException {
  /// Creates a [ForbiddenException].
  const ForbiddenException([super.message = 'Forbidden']);
}

/// Usage:
/// Thrown for HTTP 404 responses.
class NotFoundException extends AppException {
  /// Creates a [NotFoundException].
  const NotFoundException([super.message = 'Not found']);
}

/// Usage:
/// Thrown for HTTP 5xx responses.
class ServerException extends AppException {
  /// Creates a [ServerException].
  const ServerException([super.message = 'Server error']);
}

/// Usage:
/// Thrown when an auth token is missing or invalid.
class InvalidTokenException extends AppException {
  /// Creates an [InvalidTokenException].
  const InvalidTokenException([super.message = 'Invalid token']);
}

/// Usage:
/// Thrown when a stored session has expired.
class SessionExpiredException extends AppException {
  /// Creates a [SessionExpiredException].
  const SessionExpiredException([super.message = 'Session expired']);
}

/// Usage:
/// Thrown when response parsing fails.
class ParsingException extends AppException {
  /// Creates a [ParsingException].
  const ParsingException([super.message = 'Parsing error']);
}
