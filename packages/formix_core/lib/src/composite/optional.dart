import '../formix.dart';
import '../validation_result.dart';

/// Wraps a validator to make it optional - skips validation when empty.
///
/// "Empty" is determined by the [isEmpty] predicate.
/// By default, checks for empty strings.
///
/// ```dart
/// final validator = Optional<String, String>(
///   validator: emailRule,
///   isEmpty: (value) => value.isEmpty,
/// );
///
/// // Equivalent to:
/// final validator = emailRule.optional();
/// ```
class Optional<T, E> extends Formix<T, E> {
  /// Creates an [Optional] validator.
  const Optional({required this.validator, required this.isEmpty});

  /// The validator to run if value is not empty.
  final Formix<T, E> validator;

  /// Predicate that determines if the value should be considered empty.
  /// If empty, validation is skipped and returns valid.
  final bool Function(T value) isEmpty;

  @override
  ValidationResult<T, E> validate(T value) {
    if (isEmpty(value)) {
      return Valid(value);
    }
    return validator.validate(value);
  }
}

/// Wraps a validator for nullable types - skips validation when null.
///
/// ```dart
/// final validator = OptionalNullable<int, String>(
///   validator: ageRule,
/// );
///
/// validator.validate(null); // Valid(null)
/// validator.validate(25);   // Runs ageRule validation
/// ```
class OptionalNullable<T, E> extends Formix<T?, E> {
  /// Creates an [OptionalNullable] validator.
  const OptionalNullable({required this.validator});

  /// The validator to run if value is not null.
  final Formix<T, E> validator;

  @override
  ValidationResult<T?, E> validate(T? value) {
    if (value == null) {
      return const Valid(null);
    }
    final result = validator.validate(value);
    return switch (result) {
      Valid(:final value) => Valid(value),
      Invalid(:final error) => Invalid(error),
      InvalidAll(:final errors) => InvalidAll(errors),
    };
  }
}
