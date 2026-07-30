import 'dart:developer' as developer;

/// Usage:
/// Application logging facade.
///
/// Responsibilities:
/// Provides info, warning, and error logging helpers.
class LoggerService {
  LoggerService._();

  static const String _name = 'CoachaAmit';

  /// Logs an informational message.
  ///
  /// [message] is the log content.
  /// [name] optionally overrides the logger name.
  static void info(String message, {String name = _name}) {
    developer.log(message, name: name, level: 800);
  }

  /// Logs a warning message.
  ///
  /// [message] is the log content.
  /// [name] optionally overrides the logger name.
  static void warning(String message, {String name = _name}) {
    developer.log(message, name: name, level: 900);
  }

  /// Logs an error message with optional [error] and [stackTrace].
  ///
  /// [message] is the log content.
  /// [name] optionally overrides the logger name.
  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = _name,
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
