import '../validation_result.dart';

/// Type alias for async validation results.
///
/// Represents a [Future] that resolves to a [ValidationResult].
typedef AsyncValidationResult<T, E> = Future<ValidationResult<T, E>>;

/// Base class for all async validators.
///
/// Similar to [Formix] but for asynchronous validation scenarios where
/// validation requires I/O operations, network calls, or other async operations.
///
/// ## Example
///
/// ```dart
/// class EmailUniqueValidator extends AsyncFormix<String, String> {
///   final Future<bool> Function(String) checkUnique;
///
///   EmailUniqueValidator(this.checkUnique);
///
///   @override
///   AsyncValidationResult<String, String> validate(String value) async {
///     final isUnique = await checkUnique(value);
///     return isUnique ? Valid(value) : Invalid('Email already exists');
///   }
/// }
/// ```
///
/// ## Use Cases
///
/// - Server-side validation (API calls)
/// - Database uniqueness checks
/// - File system operations
/// - Rate-limited validation
/// - Debounced validation
///
/// ## Composition
///
/// Async validators can be composed using:
/// - [AsyncAllOf] - All validators must pass
/// - [AsyncAnyOf] - At least one validator must pass
/// - [AsyncChain] - Sequential async validation
///
/// See also:
/// - [Formix] for synchronous validation
/// - [AsyncRule] for predicate-based async validation
abstract class AsyncFormix<T, E> {
  /// Creates an async validator.
  const AsyncFormix();

  /// Validates the given [value] asynchronously.
  ///
  /// Returns a [Future] that resolves to a [ValidationResult].
  /// The result can be [Valid], [Invalid], or [InvalidAll].
  ///
  /// Implementations should handle errors gracefully and return
  /// appropriate validation results rather than throwing exceptions.
  AsyncValidationResult<T, E> validate(T value);
}
