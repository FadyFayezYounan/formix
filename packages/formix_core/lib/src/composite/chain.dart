import '../formix.dart';
import '../validation_result.dart';

/// Chains validators sequentially, only proceeding if the previous passes.
///
/// Unlike [AllOf], this is for dependent validations where
/// later validators should only run if earlier ones pass.
///
/// ```dart
/// final validator = Chain<String, String>([
///   requiredRule,
///   emailFormatRule,
///   uniqueEmailRule, // Only runs if format is valid
/// ]);
/// ```
class Chain<T, E> extends Formix<T, E> {
  /// Creates a [Chain] validator from a list of [validators].
  const Chain(this.validators);

  /// The list of validators to chain sequentially.
  final List<Formix<T, E>> validators;

  @override
  ValidationResult<T, E> validate(T value) {
    T currentValue = value;

    for (final validator in validators) {
      final result = validator.validate(currentValue);
      switch (result) {
        case Valid(:final value):
          currentValue = value;
        case Invalid() || InvalidAll():
          return result;
      }
    }

    return Valid(currentValue);
  }
}

/// Chains two validators, running the second only if the first passes.
///
/// This is the building block for the `andThen` extension method.
class AndThen<T, E> extends Formix<T, E> {
  /// Creates an [AndThen] validator from [first] and [second].
  const AndThen(this.first, this.second);

  /// The first validator to run.
  final Formix<T, E> first;

  /// The second validator to run if the first passes.
  final Formix<T, E> second;

  @override
  ValidationResult<T, E> validate(T value) {
    final firstResult = first.validate(value);
    switch (firstResult) {
      case Valid(:final value):
        return second.validate(value);
      case Invalid() || InvalidAll():
        return firstResult;
    }
  }
}
