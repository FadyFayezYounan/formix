import '../formix.dart';
import '../validation_result.dart';

/// Validates that AT LEAST ONE rule passes (OR logic).
///
/// Returns valid if any validator passes.
/// Returns the last error if all validators fail.
///
/// ```dart
/// final validator = AnyOf<String, String>([
///   emailRule,
///   phoneRule,
/// ]);
///
/// // Equivalent to:
/// final validator = Formix.any([emailRule, phoneRule]);
/// ```
class AnyOf<T, E> extends Formix<T, E> {
  /// Creates an [AnyOf] validator from a list of [validators].
  const AnyOf(this.validators, {this.fallbackError});

  /// The list of validators where at least one must pass.
  final List<Formix<T, E>> validators;

  /// The error to return if all validators fail.
  /// If null, returns the last error from the validators.
  final E? fallbackError;

  @override
  ValidationResult<T, E> validate(T value) {
    if (validators.isEmpty) {
      return Valid(value);
    }

    E? lastError;
    final fallback = fallbackError; // Copy to local variable for promotion

    for (final validator in validators) {
      final result = validator.validate(value);
      if (result.isValid) {
        return result;
      }
      lastError = result.errorOrNull;
    }

    // Ensure we have an error to return
    if (fallback != null) {
      return Invalid(fallback);
    }
    if (lastError != null) {
      return Invalid(lastError);
    }
    // This should never happen if validators is non-empty, but handle it safely
    throw StateError(
      'AnyOf: All validators failed but no error was available. '
      'This indicates a validator returned an invalid result.',
    );
  }
}

/// Validates that AT LEAST ONE rule passes, collecting all errors on failure.
///
/// Similar to [AnyOf], but collects all errors when all validators fail.
class AnyOfCollect<T, E> extends Formix<T, E> {
  /// Creates an [AnyOfCollect] validator from a list of [validators].
  const AnyOfCollect(this.validators);

  /// The list of validators where at least one must pass.
  final List<Formix<T, E>> validators;

  @override
  ValidationResult<T, E> validate(T value) {
    if (validators.isEmpty) {
      return Valid(value);
    }

    final errors = <E>[];

    for (final validator in validators) {
      final result = validator.validate(value);
      if (result.isValid) {
        return result;
      }
      errors.addAll(result.errors);
    }

    return errors.length == 1 ? Invalid(errors.first) : InvalidAll(errors);
  }
}
