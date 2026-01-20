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
