import '../formix.dart';
import '../validation_result.dart';

/// Conditionally applies validation based on a predicate.
///
/// If [condition] returns `true`, runs [validator].
/// Otherwise, returns valid without running validation.
///
/// ```dart
/// final validator = When<String, String>(
///   condition: (value) => value.isNotEmpty,
///   validator: emailRule,
/// );
///
/// // Equivalent to:
/// final validator = emailRule.when((value) => value.isNotEmpty);
/// ```
class When<T, E> extends Formix<T, E> {
  /// Creates a [When] validator.
  const When({required this.condition, required this.validator});

  /// The condition that determines whether to validate.
  final bool Function(T value) condition;

  /// The validator to run if [condition] is true.
  final Formix<T, E> validator;

  @override
  ValidationResult<T, E> validate(T value) {
    if (condition(value)) {
      return validator.validate(value);
    }
    return Valid(value);
  }
}

/// Conditionally applies one of two validators based on a predicate.
///
/// If [condition] returns `true`, runs [thenValidator].
/// Otherwise, runs [elseValidator] if provided, or returns valid.
///
/// ```dart
/// final validator = WhenElse<String, String>(
///   condition: (value) => value.startsWith('+'),
///   thenValidator: phoneRule,
///   elseValidator: emailRule,
/// );
/// ```
class WhenElse<T, E> extends Formix<T, E> {
  /// Creates a [WhenElse] validator.
  const WhenElse({
    required this.condition,
    required this.thenValidator,
    this.elseValidator,
  });

  /// The condition that determines which validator to run.
  final bool Function(T value) condition;

  /// The validator to run if [condition] is true.
  final Formix<T, E> thenValidator;

  /// The validator to run if [condition] is false.
  /// If null, returns valid when condition is false.
  final Formix<T, E>? elseValidator;

  @override
  ValidationResult<T, E> validate(T value) {
    if (condition(value)) {
      return thenValidator.validate(value);
    }
    if (elseValidator != null) {
      return elseValidator!.validate(value);
    }
    return Valid(value);
  }
}

/// Inverse of [When] - validates only when condition is false.
///
/// ```dart
/// final validator = WhenNot<String, String>(
///   condition: (value) => value.isEmpty,
///   validator: emailRule,
/// );
///
/// // Equivalent to:
/// final validator = emailRule.whenNot((value) => value.isEmpty);
/// ```
class WhenNot<T, E> extends Formix<T, E> {
  /// Creates a [WhenNot] validator.
  const WhenNot({required this.condition, required this.validator});

  /// The condition that determines whether to skip validation.
  final bool Function(T value) condition;

  /// The validator to run if [condition] is false.
  final Formix<T, E> validator;

  @override
  ValidationResult<T, E> validate(T value) {
    if (!condition(value)) {
      return validator.validate(value);
    }
    return Valid(value);
  }
}
