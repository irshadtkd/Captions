/// Usage:
/// Domain-level failure types returned by repositories.
///
/// Responsibilities:
/// Represents handled error states without exposing exceptions to UI.
abstract class Failure {
  /// Creates a [Failure] with a human-readable [message].
  const Failure(this.message);

  /// User-facing description of the failure.
  final String message;
}

/// Usage:
/// Represents a missing network connection.
class NoInternetFailure extends Failure {
  /// Creates a [NoInternetFailure] with the given [message].
  const NoInternetFailure(super.message);
}

/// Usage:
/// Represents a request timeout.
class TimeoutFailure extends Failure {
  /// Creates a [TimeoutFailure] with the given [message].
  const TimeoutFailure(super.message);
}

/// Usage:
/// Represents an unauthorized (401) response.
class UnauthorizedFailure extends Failure {
  /// Creates an [UnauthorizedFailure] with the given [message].
  const UnauthorizedFailure(super.message);
}

/// Usage:
/// Represents a forbidden (403) response.
class ForbiddenFailure extends Failure {
  /// Creates a [ForbiddenFailure] with the given [message].
  const ForbiddenFailure(super.message);
}

/// Usage:
/// Represents a not-found (404) response.
class NotFoundFailure extends Failure {
  /// Creates a [NotFoundFailure] with the given [message].
  const NotFoundFailure(super.message);
}

/// Usage:
/// Represents a server-side error response.
class ServerFailure extends Failure {
  /// Creates a [ServerFailure] with the given [message].
  const ServerFailure(super.message);
}

/// Usage:
/// Represents an invalid or missing auth token.
class InvalidTokenFailure extends Failure {
  /// Creates an [InvalidTokenFailure] with the given [message].
  const InvalidTokenFailure(super.message);
}

/// Usage:
/// Represents an expired user session.
class SessionExpiredFailure extends Failure {
  /// Creates a [SessionExpiredFailure] with the given [message].
  const SessionExpiredFailure(super.message);
}

/// Usage:
/// Represents a response parsing error.
class ParsingFailure extends Failure {
  /// Creates a [ParsingFailure] with the given [message].
  const ParsingFailure(super.message);
}

/// Usage:
/// Represents an unexpected uncategorized error.
class UnexpectedFailure extends Failure {
  /// Creates an [UnexpectedFailure] with the given [message].
  const UnexpectedFailure(super.message);
}
