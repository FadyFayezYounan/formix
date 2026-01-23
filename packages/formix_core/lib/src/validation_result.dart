/// Immutable result of a validation operation.
///
/// Use pattern matching to handle the result:
///
/// ```dart
/// switch (result) {
///   case Valid(:final value):
///     print('Valid: $value');
///   case Invalid(:final error):
///     print('Error: $error');
///   case InvalidAll(:final errors):
///     print('Errors: $errors');
/// }
/// ```
sealed class ValidationResult<T, E> {
  const ValidationResult();

  const factory ValidationResult.valid(T value) = Valid<T, E>;

  const factory ValidationResult.invalid(E error) = Invalid<T, E>;

  const factory ValidationResult.invalidAll(List<E> errors) = InvalidAll<T, E>;

  /// Returns `true` if this result represents a valid value.
  bool get isValid;

  /// Returns `true` if this result represents an invalid value.
  bool get isInvalid => !isValid;

  /// Returns the value if valid, or `null` if invalid.
  T? get valueOrNull;

  /// Returns the first error if invalid, or `null` if valid.
  E? get errorOrNull;

  /// Returns all errors if invalid, or empty list if valid.
  List<E> get errors;

  /// Transforms this result by applying [onValid] or [onInvalid].
  R fold<R>({
    required R Function(T value) onValid,
    required R Function(List<E> errors) onInvalid,
  });

  /// Maps the value if valid, returns same invalid result otherwise.
  ValidationResult<R, E> map<R>(R Function(T value) transform);

  /// Maps the error(s) if invalid, returns same valid result otherwise.
  /// Maps the error(s) if invalid, returns same valid result otherwise.
  ValidationResult<T, E2> mapError<E2>(E2 Function(E error) transform);

  /// Exhaustive pattern matching.
  R when<R>({
    required R Function(T value) valid,
    required R Function(E error) invalid,
    required R Function(List<E> errors) invalidAll,
  });

  /// Optional pattern matching with default fallback.
  R maybeWhen<R>({
    R Function(T value)? valid,
    R Function(E error)? invalid,
    R Function(List<E> errors)? invalidAll,
    required R Function() orElse,
  });
}

/// Represents a successful validation.
final class Valid<T, E> extends ValidationResult<T, E> {
  /// Creates a valid result with [value].
  const Valid(this.value);

  /// The validated value.
  final T value;

  @override
  bool get isValid => true;

  @override
  T? get valueOrNull => value;

  @override
  E? get errorOrNull => null;

  @override
  List<E> get errors => const [];

  @override
  R fold<R>({
    required R Function(T value) onValid,
    required R Function(List<E> errors) onInvalid,
  }) =>
      onValid(value);

  @override
  ValidationResult<R, E> map<R>(R Function(T value) transform) =>
      Valid(transform(value));

  @override
  ValidationResult<T, E2> mapError<E2>(E2 Function(E error) transform) =>
      Valid(value);

  @override
  R when<R>({
    required R Function(T value) valid,
    required R Function(E error) invalid,
    required R Function(List<E> errors) invalidAll,
  }) =>
      valid(value);

  @override
  R maybeWhen<R>({
    R Function(T value)? valid,
    R Function(E error)? invalid,
    R Function(List<E> errors)? invalidAll,
    required R Function() orElse,
  }) {
    if (valid != null) return valid(value);
    return orElse();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Valid<T, E> && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Valid($value)';
}

/// Represents a failed validation with a single error.
final class Invalid<T, E> extends ValidationResult<T, E> {
  /// Creates an invalid result with [error].
  const Invalid(this.error);

  /// The validation error.
  final E error;

  @override
  bool get isValid => false;

  @override
  T? get valueOrNull => null;

  @override
  E? get errorOrNull => error;

  @override
  List<E> get errors => [error];

  @override
  R fold<R>({
    required R Function(T value) onValid,
    required R Function(List<E> errors) onInvalid,
  }) =>
      onInvalid([error]);

  @override
  ValidationResult<R, E> map<R>(R Function(T value) transform) =>
      Invalid(error);

  @override
  ValidationResult<T, E2> mapError<E2>(E2 Function(E error) transform) =>
      Invalid(transform(error));

  @override
  R when<R>({
    required R Function(T value) valid,
    required R Function(E error) invalid,
    required R Function(List<E> errors) invalidAll,
  }) =>
      invalid(error);

  @override
  R maybeWhen<R>({
    R Function(T value)? valid,
    R Function(E error)? invalid,
    R Function(List<E> errors)? invalidAll,
    required R Function() orElse,
  }) {
    if (invalid != null) return invalid(error);
    return orElse();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Invalid<T, E> && error == other.error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'Invalid($error)';
}

/// Represents a failed validation with multiple errors.
///
/// Used when collecting all errors instead of failing fast.
final class InvalidAll<T, E> extends ValidationResult<T, E> {
  /// Creates an invalid result with multiple [errors].
  const InvalidAll(this.errors);
  @override
  final List<E> errors;

  @override
  bool get isValid => false;

  @override
  T? get valueOrNull => null;

  @override
  E? get errorOrNull => errors.isNotEmpty ? errors.first : null;

  @override
  R fold<R>({
    required R Function(T value) onValid,
    required R Function(List<E> errors) onInvalid,
  }) =>
      onInvalid(errors);

  @override
  ValidationResult<R, E> map<R>(R Function(T value) transform) =>
      InvalidAll(errors);

  @override
  ValidationResult<T, E2> mapError<E2>(E2 Function(E error) transform) =>
      InvalidAll(errors.map(transform).toList());

  @override
  R when<R>({
    required R Function(T value) valid,
    required R Function(E error) invalid,
    required R Function(List<E> errors) invalidAll,
  }) =>
      invalidAll(errors);

  @override
  R maybeWhen<R>({
    R Function(T value)? valid,
    R Function(E error)? invalid,
    R Function(List<E> errors)? invalidAll,
    required R Function() orElse,
  }) {
    if (invalidAll != null) return invalidAll(errors);
    return orElse();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvalidAll<T, E> && _listEquals(errors, other.errors);

  @override
  int get hashCode => Object.hashAll(errors);

  @override
  String toString() => 'InvalidAll($errors)';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
