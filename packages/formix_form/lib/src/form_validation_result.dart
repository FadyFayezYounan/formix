import 'field_path.dart';

typedef FormFieldErrors<E> = Map<FieldPath, List<E>>;

typedef StringFieldErrors<E> = Map<String, List<E>>;

/// Result of a form validation operation.
class FormValidationResult<T, E> {
  /// Creates a result with [value] and [errors].
  const FormValidationResult({required this.value, required this.errors});

  /// The validated form value.
  final T value;

  /// Field-level errors.
  final FormFieldErrors<E> errors;

  /// Returns `true` if there are no errors.
  bool get isValid => errors.isEmpty;

  /// Returns `true` if there is at least one error.
  bool get isInvalid => !isValid;

  /// Returns errors as a string-keyed map.
  StringFieldErrors<E> get errorsByPath =>
      Map<String, List<E>>.fromEntries(
        errors.entries.map((entry) => MapEntry(entry.key.toString(), entry.value)),
      );
}
