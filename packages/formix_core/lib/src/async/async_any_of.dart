import '../validation_result.dart';
import 'async_formix.dart';

/// Validates that AT LEAST ONE async validator passes (OR logic).
///
/// Returns valid if any validator passes. Runs validators in parallel
/// and returns as soon as one succeeds.
///
/// ## Example
///
/// ```dart
/// final validator = AsyncAnyOf<String, String>([
///   emailValidator,
///   phoneValidator,
/// ], fallbackError: 'Invalid contact');
///
/// final result = await validator.validate('test@example.com');
/// // Returns Valid if either email or phone format is valid
/// ```
///
/// ## Performance
///
/// Validators run in parallel, so validation completes as soon as
/// any validator returns Valid, potentially before all validators finish.
///
/// See also:
/// - [AsyncAnyOfCollect] for collecting all errors when all fail
/// - [AsyncAllOf] for AND logic
class AsyncAnyOf<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncAnyOf] validator.
  const AsyncAnyOf(this.validators, {this.fallbackError});

  /// The list of async validators where at least one must pass.
  final List<AsyncFormix<T, E>> validators;

  /// The error to return if all validators fail.
  /// If null, returns the last error from the validators.
  final E? fallbackError;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    if (validators.isEmpty) {
      return Valid(value);
    }

    // Run all validators in parallel
    final results = await Future.wait(
      validators.map((validator) => validator.validate(value)),
    );

    // Find first valid result
    for (final result in results) {
      if (result.isValid) {
        return result;
      }
    }

    // All failed - return fallback or last error
    final fallback = fallbackError;
    if (fallback != null) {
      return Invalid(fallback);
    }

    final lastError = results.last.errorOrNull;
    if (lastError != null) {
      return Invalid(lastError);
    }

    // This should never happen if validators is non-empty, but handle it safely
    throw StateError(
      'AsyncAnyOf: All validators failed but no error was available. '
      'This indicates a validator returned an invalid result.',
    );
  }
}

/// Validates that AT LEAST ONE async validator passes, collecting all errors.
///
/// Similar to [AsyncAnyOf], but collects all errors when all validators fail.
///
/// ## Example
///
/// ```dart
/// final validator = AsyncAnyOfCollect<String, String>([
///   emailValidator,
///   phoneValidator,
/// ]);
///
/// final result = await validator.validate('invalid');
/// // Returns InvalidAll with errors from both validators
/// ```
///
/// ## Use Cases
///
/// - Showing users why all alternative validations failed
/// - Debugging validation issues
/// - Providing comprehensive error feedback
class AsyncAnyOfCollect<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncAnyOfCollect] validator.
  const AsyncAnyOfCollect(this.validators);

  /// The list of async validators where at least one must pass.
  final List<AsyncFormix<T, E>> validators;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    if (validators.isEmpty) {
      return Valid(value);
    }

    // Run all validators in parallel
    final results = await Future.wait(
      validators.map((validator) => validator.validate(value)),
    );

    // Find first valid result
    for (final result in results) {
      if (result.isValid) {
        return result;
      }
    }

    // All failed - collect errors
    final errors = <E>[];
    for (final result in results) {
      errors.addAll(result.errors);
    }

    return errors.length == 1 ? Invalid(errors.first) : InvalidAll(errors);
  }
}
