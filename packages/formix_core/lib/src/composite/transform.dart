import '../formix.dart';
import '../validation_result.dart';

/// Transforms a value before validation.
///
/// Useful for parsing strings into other types before validation.
///
/// ```dart
/// final validator = Transform<String, int, String>(
///   transform: int.tryParse,
///   onNull: 'Please enter a valid number',
///   then: positiveRule,
/// );
/// ```
class Transform<TIn, TOut, E> extends Formix<TIn, E> {
  /// Creates a [Transform] validator.
  const Transform({
    required this.transform,
    required this.onNull,
    required this.then,
  });

  /// The transformation function.
  /// Returns null if transformation fails.
  final TOut? Function(TIn value) transform;

  /// The error to return if [transform] returns null.
  final E onNull;

  /// The validator to run on the transformed value.
  final Formix<TOut, E> then;

  @override
  ValidationResult<TIn, E> validate(TIn value) {
    final transformed = transform(value);
    if (transformed == null) {
      return Invalid(onNull);
    }
    final result = then.validate(transformed);
    return switch (result) {
      Valid() => Valid(value),
      Invalid(:final error) => Invalid(error),
      InvalidAll(:final errors) => InvalidAll(errors),
    };
  }
}

/// Maps a validator's output value.
///
/// ```dart
/// final validator = MapValue<String, String, String>(
///   validator: trimRule,
///   mapper: (value) => value.toLowerCase(),
/// );
/// ```
class MapValue<TIn, TOut, E> extends Formix<TIn, E> {
  /// Creates a [MapValue] validator.
  const MapValue({required this.validator, required this.mapper});

  /// The underlying validator.
  final Formix<TIn, E> validator;

  /// The function to map the valid value.
  final TOut Function(TIn value) mapper;

  @override
  ValidationResult<TIn, E> validate(TIn value) {
    return validator.validate(value);
  }
}

/// Maps a validator's error type.
///
/// ```dart
/// final stringErrorValidator = MapError<String, EnumError, String>(
///   validator: enumErrorValidator,
///   mapper: (error) => error.toString(),
/// );
/// ```
class MapError<T, EIn, EOut> extends Formix<T, EOut> {
  /// Creates a [MapError] validator.
  const MapError({required this.validator, required this.mapper});

  /// The underlying validator.
  final Formix<T, EIn> validator;

  /// The function to map errors.
  final EOut Function(EIn error) mapper;

  @override
  ValidationResult<T, EOut> validate(T value) {
    return validator.validate(value).mapError(mapper);
  }
}

/// Recovers from validation errors with a default value.
///
/// ```dart
/// final validator = Recover<int, String>(
///   validator: ageRule,
///   onError: (errors) => 0, // Default to 0 on invalid
/// );
/// ```
class Recover<T, E> extends Formix<T, E> {
  /// Creates a [Recover] validator.
  const Recover({required this.validator, required this.onError});

  /// The underlying validator.
  final Formix<T, E> validator;

  /// The function to produce a recovery value from errors.
  final T Function(List<E> errors) onError;

  @override
  ValidationResult<T, E> validate(T value) {
    final result = validator.validate(value);
    return switch (result) {
      Valid() => result,
      Invalid(:final error) => Valid(onError([error])),
      InvalidAll(:final errors) => Valid(onError(errors)),
    };
  }
}

/// Applies side effects without affecting validation.
///
/// Useful for logging, debugging, or analytics.
///
/// ```dart
/// final validator = Tap<String, String>(
///   validator: emailRule,
///   onValid: (value) => print('Valid: $value'),
///   onInvalid: (errors) => print('Invalid: $errors'),
/// );
/// ```
class Tap<T, E> extends Formix<T, E> {
  /// Creates a [Tap] validator.
  const Tap({required this.validator, this.onValid, this.onInvalid});

  /// The underlying validator.
  final Formix<T, E> validator;

  /// Called when validation succeeds.
  final void Function(T value)? onValid;

  /// Called when validation fails.
  final void Function(List<E> errors)? onInvalid;

  @override
  ValidationResult<T, E> validate(T value) {
    final result = validator.validate(value);
    switch (result) {
      case Valid(:final value):
        onValid?.call(value);
      case Invalid(:final error):
        onInvalid?.call([error]);
      case InvalidAll(:final errors):
        onInvalid?.call(errors);
    }
    return result;
  }
}
