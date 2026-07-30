import '../error/failures.dart';

/// Usage:
/// Wraps success or failure outcomes from repositories and use cases.
///
/// Responsibilities:
/// Carries either [data] on success or a [failure] on error.
sealed class Result<T> {
  const Result();
}

/// Usage:
/// Successful result carrying [data].
class Success<T> extends Result<T> {
  /// Creates a [Success] with the given [data].
  const Success(this.data);

  /// Successful payload.
  final T data;
}

/// Usage:
/// Failed result carrying a domain [failure].
class ErrorResult<T> extends Result<T> {
  /// Creates an [ErrorResult] with the given [failure].
  const ErrorResult(this.failure);

  /// Domain failure describing what went wrong.
  final Failure failure;
}
