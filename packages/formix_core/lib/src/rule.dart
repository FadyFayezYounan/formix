import 'formix.dart';
import 'validation_result.dart';

/// A single validation rule.
///
/// Rules are the building blocks of validation in Formix.
/// They validate a value of type [T] and return either success
/// or an error of type [E].
///
/// ## Creating Rules
///
/// Use [PredicateRule] for simple predicate-based validation:
///
/// ```dart
/// final notEmpty = PredicateRule<String, String>(
///   predicate: (value) => value.isNotEmpty,
///   error: 'Cannot be empty',
/// );
/// ```
///
/// Or extend [Rule] for more complex logic:
///
/// ```dart
/// class EmailRule extends Rule<String, String> {
///   @override
///   ValidationResult<String, String> validate(String value) {
///     final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
///     return regex.hasMatch(value)
///         ? Valid(value)
///         : const Invalid('Invalid email format');
///   }
/// }
/// ```
abstract class Rule<T, E> extends Formix<T, E> {
  /// Creates a [Rule] instance.
  const Rule();
}

/// A rule defined by a predicate function.
///
/// This is the simplest way to create a validation rule.
/// The [predicate] returns `true` if the value is valid,
/// `false` if it should produce [error].
///
/// ```dart
/// final positiveNumber = PredicateRule<int, String>(
///   predicate: (value) => value > 0,
///   error: 'Must be positive',
/// );
/// ```
class PredicateRule<T, E> extends Rule<T, E> {
  /// Creates a rule from a [predicate] and [error].
  const PredicateRule({required this.predicate, required this.error});

  /// The predicate that determines validity.
  /// Returns `true` if the value is valid.
  final bool Function(T value) predicate;

  /// The error to return if the predicate returns `false`.
  final E error;

  @override
  ValidationResult<T, E> validate(T value) {
    return predicate(value) ? Valid(value) : Invalid(error);
  }
}

/// A rule defined by a validation function.
///
/// Use this for more complex validation logic that needs
/// to return different errors based on the value.
///
/// ```dart
/// final ageRule = FunctionRule<int, AgeError>(
///   validator: (value) {
///     if (value < 0) return const Invalid(AgeError.negative);
///     if (value > 150) return const Invalid(AgeError.tooHigh);
///     return Valid(value);
///   },
/// );
/// ```
class FunctionRule<T, E> extends Rule<T, E> {
  /// Creates a rule from a [validator] function.
  const FunctionRule({required this.validator});

  /// The validation function.
  final ValidationResult<T, E> Function(T value) validator;

  @override
  ValidationResult<T, E> validate(T value) => validator(value);
}
