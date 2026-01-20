/// Defines how null values are handled in field validation.
///
/// Used with `toFieldValidator()` to configure null handling.
sealed class NullPolicy<E> {
  const NullPolicy();

  /// Treats null as an empty string.
  ///
  /// This is the default behavior and allows validators like
  /// `StringRules.required()` to catch null values.
  ///
  /// ```dart
  /// validator.toFieldValidator(
  ///   nullPolicy: NullPolicy.treatAsEmpty(),
  /// )
  /// ```
  const factory NullPolicy.treatAsEmpty() = TreatAsEmpty<E>;

  /// Treats null as immediately invalid with the given error.
  ///
  /// Validation is skipped and the error is returned directly.
  ///
  /// ```dart
  /// validator.toFieldValidator(
  ///   nullPolicy: NullPolicy.invalid(error: 'Field is required'),
  /// )
  /// ```
  const factory NullPolicy.invalid({required E error}) = TreatAsInvalid<E>;

  /// Transforms null to a custom default value.
  ///
  /// ```dart
  /// validator.toFieldValidator(
  ///   nullPolicy: NullPolicy.transform(() => 'default'),
  /// )
  /// ```
  const factory NullPolicy.transform(String Function() transform) =
      TransformNull<E>;
}

/// Treats null as an empty string.
final class TreatAsEmpty<E> extends NullPolicy<E> {
  const TreatAsEmpty();
}

/// Treats null as immediately invalid.
final class TreatAsInvalid<E> extends NullPolicy<E> {
  /// The error to return when the value is null.
  final E error;

  const TreatAsInvalid({required this.error});
}

/// Transforms null to a default value.
final class TransformNull<E> extends NullPolicy<E> {
  /// The function that provides the default value.
  final String Function() transform;

  const TransformNull(this.transform);
}
