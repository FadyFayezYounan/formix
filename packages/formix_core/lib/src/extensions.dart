import 'formix.dart' as base;
import 'composite/all_of.dart';
import 'composite/any_of.dart';
import 'composite/chain.dart';
import 'composite/conditional.dart';
import 'composite/optional.dart';
import 'composite/transform.dart';

/// Extension methods for [Formix] that provide ergonomic composition.
extension FormixExtensions<T, E> on base.Formix<T, E> {
  /// Chains this validator with [next], running [next] only if this passes.
  ///
  /// ```dart
  /// final validator = requiredRule
  ///   .andThen(emailFormatRule)
  ///   .andThen(uniqueEmailRule);
  /// ```
  base.Formix<T, E> andThen(base.Formix<T, E> next) => AndThen(this, next);

  /// Conditionally applies this validator based on [condition].
  ///
  /// If [condition] returns `true`, runs this validator.
  /// Otherwise, returns valid without running validation.
  ///
  /// ```dart
  /// final validator = emailRule.when((value) => value.isNotEmpty);
  /// ```
  base.Formix<T, E> when(bool Function(T value) condition) =>
      When(condition: condition, validator: this);

  /// Conditionally skips this validator based on [condition].
  ///
  /// If [condition] returns `true`, skips validation and returns valid.
  /// Otherwise, runs this validator.
  ///
  /// ```dart
  /// final validator = emailRule.whenNot((value) => value.isEmpty);
  /// ```
  base.Formix<T, E> whenNot(bool Function(T value) condition) =>
      WhenNot(condition: condition, validator: this);

  /// Makes this validator optional - skips validation when empty.
  ///
  /// By default, uses [defaultIsEmpty] which checks for empty strings.
  /// Provide custom [isEmpty] predicate for other types.
  ///
  /// ```dart
  /// final optionalEmail = emailRule.optional();
  /// optionalEmail.validate(''); // Valid
  /// optionalEmail.validate('test@example.com'); // Runs validation
  /// ```
  base.Formix<T, E> optional({bool Function(T value)? isEmpty}) =>
      Optional(validator: this, isEmpty: isEmpty ?? _defaultIsEmpty);

  /// Maps errors from type [E] to type [E2].
  ///
  /// ```dart
  /// final stringErrorValidator = enumValidator.mapError(
  ///   (error) => error.toString(),
  /// );
  /// ```
  base.Formix<T, E2> mapError<E2>(E2 Function(E error) mapper) =>
      MapError(validator: this, mapper: mapper);

  /// Recovers from validation errors with a default value.
  ///
  /// ```dart
  /// final safeValidator = ageRule.recover(
  ///   onError: (errors) => 0,
  /// );
  /// ```
  base.Formix<T, E> recover(T Function(List<E> errors) onError) =>
      Recover(validator: this, onError: onError);

  /// Applies side effects without affecting validation.
  ///
  /// ```dart
  /// final debugValidator = emailRule.tap(
  ///   onValid: (value) => print('Valid: $value'),
  ///   onInvalid: (errors) => print('Errors: $errors'),
  /// );
  /// ```
  base.Formix<T, E> tap({
    void Function(T value)? onValid,
    void Function(List<E> errors)? onInvalid,
  }) =>
      Tap(validator: this, onValid: onValid, onInvalid: onInvalid);
}

/// Static factory class for creating validators.
///
/// Provides a clean, readable API for common patterns:
///
/// ```dart
/// final validator = Validate.all<String, String>([
///   rule1,
///   rule2,
/// ]);
/// ```
abstract final class Validate {
  /// Creates a validator that requires ALL rules to pass (AND logic).
  ///
  /// Fails fast on the first error.
  ///
  /// ```dart
  /// final validator = Validate.all<String, String>([
  ///   requiredRule,
  ///   emailRule,
  /// ]);
  /// ```
  static base.Formix<T, E> all<T, E>(List<base.Formix<T, E>> validators) =>
      AllOf(validators);

  /// Creates a validator that requires ALL rules to pass, collecting all errors.
  ///
  /// Continues validation after errors to collect all failures.
  ///
  /// ```dart
  /// final validator = Validate.allCollect<String, String>([
  ///   requiredRule,
  ///   emailRule,
  /// ]);
  /// ```
  static base.Formix<T, E> allCollect<T, E>(
          List<base.Formix<T, E>> validators) =>
      AllOfCollect(validators);

  /// Creates a validator that requires AT LEAST ONE rule to pass (OR logic).
  ///
  /// ```dart
  /// final validator = Validate.any<String, String>([
  ///   emailRule,
  ///   phoneRule,
  /// ]);
  /// ```
  static base.Formix<T, E> any<T, E>(
    List<base.Formix<T, E>> validators, {
    E? fallbackError,
  }) =>
      AnyOf(validators, fallbackError: fallbackError);

  /// Creates a validator that chains validators sequentially.
  ///
  /// Only proceeds to the next validator if the previous passes.
  ///
  /// ```dart
  /// final validator = Validate.chain<String, String>([
  ///   requiredRule,
  ///   emailRule,
  ///   uniqueEmailRule,
  /// ]);
  /// ```
  static base.Formix<T, E> chain<T, E>(List<base.Formix<T, E>> validators) =>
      Chain(validators);

  /// Creates a conditional validator.
  ///
  /// If [condition] returns `true`, runs [then].
  /// Otherwise, runs [orElse] if provided, or returns valid.
  ///
  /// ```dart
  /// final validator = Validate.when<String, String>(
  ///   condition: (value) => value.startsWith('+'),
  ///   then: phoneRule,
  ///   orElse: emailRule,
  /// );
  /// ```
  static base.Formix<T, E> when<T, E>({
    required bool Function(T value) condition,
    required base.Formix<T, E> then,
    base.Formix<T, E>? orElse,
  }) =>
      WhenElse(
        condition: condition,
        thenValidator: then,
        elseValidator: orElse,
      );

  /// Creates a transform validator that parses input before validation.
  ///
  /// ```dart
  /// final validator = Validate.transform<String, int, String>(
  ///   transform: int.tryParse,
  ///   onNull: 'Please enter a valid number',
  ///   then: positiveRule,
  /// );
  /// ```
  static base.Formix<TIn, E> transform<TIn, TOut, E>({
    required TOut? Function(TIn value) transform,
    required E onNull,
    required base.Formix<TOut, E> then,
  }) =>
      Transform(transform: transform, onNull: onNull, then: then);
}

// Default empty check for common types
bool _defaultIsEmpty<T>(T value) {
  if (value is String) return value.isEmpty;
  if (value is Iterable) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}
