import '../formix.dart';
import '../validation_result.dart';

/// Validates that ALL rules pass (AND logic).
///
/// By default, fails fast on the first error.
/// Use [AllOfCollect] to collect all errors instead.
///
/// ```dart
/// final validator = AllOf<String, String>([
///   rule1,
///   rule2,
///   rule3,
/// ]);
///
/// // Equivalent to:
/// final validator = Formix.all([rule1, rule2, rule3]);
/// ```
class AllOf<T, E> extends Formix<T, E> {
  /// Creates an [AllOf] validator from a list of [validators].
  const AllOf(this.validators);

  /// The list of validators that must all pass.
  final List<Formix<T, E>> validators;

  @override
  ValidationResult<T, E> validate(T value) {
    for (final validator in validators) {
      final result = validator.validate(value);
      if (result.isInvalid) {
        return result;
      }
    }
    return Valid(value);
  }
}

/// Validates that ALL rules pass, collecting all errors.
///
/// Unlike [AllOf], this continues validation after errors
/// to collect all failures.
///
/// ```dart
/// final validator = AllOfCollect<String, String>([
///   rule1,
///   rule2,
///   rule3,
/// ]);
///
/// final result = validator.validate('test');
/// // If multiple rules fail, result is InvalidAll with all errors
/// ```
class AllOfCollect<T, E> extends Formix<T, E> {
  /// Creates an [AllOfCollect] validator from a list of [validators].
  const AllOfCollect(this.validators);

  /// The list of validators that must all pass.
  final List<Formix<T, E>> validators;

  @override
  ValidationResult<T, E> validate(T value) {
    final errors = <E>[];

    for (final validator in validators) {
      final result = validator.validate(value);
      errors.addAll(result.errors);
    }

    if (errors.isEmpty) {
      return Valid(value);
    }

    return errors.length == 1 ? Invalid(errors.first) : InvalidAll(errors);
  }
}

/// Validates that ALL rules pass, collecting errors up to a maximum limit.
///
/// Similar to [AllOfCollect], but stops collecting errors once [maxErrors]
/// is reached. This improves performance when you only need to show a
/// limited number of errors to the user.
///
/// ```dart
/// final validator = AllOfCollectLimited<String, String>(
///   [rule1, rule2, rule3, rule4, rule5],
///   maxErrors: 3, // Stop after 3 errors
/// );
///
/// final result = validator.validate('test');
/// // result.errors will have at most 3 errors
/// ```
class AllOfCollectLimited<T, E> extends Formix<T, E> {
  /// Creates an [AllOfCollectLimited] validator.
  ///
  /// [validators] - The list of validators to run.
  /// [maxErrors] - Maximum number of errors to collect before stopping.
  ///               Defaults to 5.
  const AllOfCollectLimited(
    this.validators, {
    this.maxErrors = 5,
  }) : assert(maxErrors > 0, 'maxErrors must be positive');

  /// The list of validators that must all pass.
  final List<Formix<T, E>> validators;

  /// The maximum number of errors to collect.
  final int maxErrors;

  @override
  ValidationResult<T, E> validate(T value) {
    final errors = <E>[];

    for (final validator in validators) {
      // Short-circuit if we've collected enough errors
      if (errors.length >= maxErrors) break;

      final result = validator.validate(value);
      for (final error in result.errors) {
        errors.add(error);
        if (errors.length >= maxErrors) break;
      }
    }

    if (errors.isEmpty) {
      return Valid(value);
    }

    return errors.length == 1 ? Invalid(errors.first) : InvalidAll(errors);
  }
}
