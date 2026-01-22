import '../validation_result.dart';
import 'async_formix.dart';

/// Validates that ALL async validators pass (AND logic).
///
/// Runs all validators and fails fast - returns the first error encountered.
/// Validators run in parallel for better performance.
///
/// ## Example
///
/// ```dart
/// final validator = AsyncAllOf<String, String>([
///   emailFormatRule,
///   emailUniqueRule,
///   emailDomainRule,
/// ]);
///
/// final result = await validator.validate('test@example.com');
/// ```
///
/// ## Performance
///
/// Validators run in parallel using [Future.wait], but fail-fast behavior
/// means validation stops as soon as one validator fails.
///
/// See also:
/// - [AsyncAllOfCollect] for collecting all errors
/// - [AsyncAnyOf] for OR logic
class AsyncAllOf<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncAllOf] validator.
  const AsyncAllOf(this.validators);

  /// The list of async validators where all must pass.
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

    // Find first error (fail fast)
    for (final result in results) {
      if (result.isInvalid) {
        return result;
      }
    }

    return Valid(value);
  }
}

/// Validates that ALL async validators pass, collecting all errors.
///
/// Similar to [AsyncAllOf], but collects all errors instead of failing fast.
/// All validators are executed in parallel.
///
/// ## Example
///
/// ```dart
/// final validator = AsyncAllOfCollect<String, String>([
///   emailFormatRule,
///   emailUniqueRule,
///   emailDomainRule,
/// ]);
///
/// final result = await validator.validate('invalid@@@');
/// // Returns InvalidAll with all errors
/// ```
///
/// ## Use Cases
///
/// - Form validation where you want to show all errors at once
/// - Comprehensive validation reports
/// - Bulk validation operations
///
/// ## Performance
///
/// All validators run in parallel, so total time is approximately
/// the time of the slowest validator.
class AsyncAllOfCollect<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncAllOfCollect] validator.
  const AsyncAllOfCollect(this.validators);

  /// The list of async validators where all must pass.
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

    // Collect all errors
    final errors = <E>[];
    for (final result in results) {
      errors.addAll(result.errors);
    }

    if (errors.isEmpty) {
      return Valid(value);
    }

    return errors.length == 1 ? Invalid(errors.first) : InvalidAll(errors);
  }
}
