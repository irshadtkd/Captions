/// Usage:
/// Shared input validation helpers.
///
/// Responsibilities:
/// Validates form and domain input values.
class Validators {
  Validators._();

  /// Returns `true` when [value] is a non-empty trimmed string.
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }
}
