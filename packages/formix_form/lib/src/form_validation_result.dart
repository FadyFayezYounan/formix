/// Represents the result of validating an entire form.
///
/// Contains field-level errors mapped by field path.
///
/// ## Example
///
/// ```dart
/// final result = formValidator.validate(form);
///
/// if (result.isValid) {
///   // Form is valid, submit it
///   submitForm(form);
/// } else {
///   // Show errors
///   for (final entry in result.errors.entries) {
///     print('${entry.key}: ${entry.value}');
///   }
/// }
/// ```
class FormValidationResult<E> {
  /// Errors mapped by field path.
  ///
  /// Empty if the form is valid.
  final Map<String, List<E>> errors;

  /// Creates a valid form result with no errors.
  const FormValidationResult.valid() : errors = const {};

  /// Creates an invalid form result with errors.
  const FormValidationResult.invalid(this.errors);

  /// Whether the form is valid (no errors).
  bool get isValid => errors.isEmpty;

  /// Whether the form is invalid (has errors).
  bool get isInvalid => errors.isNotEmpty;

  /// Gets errors for a specific field.
  List<E> errorsFor(String fieldPath) => errors[fieldPath] ?? [];

  /// Gets the first error for a specific field, if any.
  E? firstErrorFor(String fieldPath) {
    final fieldErrors = errors[fieldPath];
    return fieldErrors?.isNotEmpty == true ? fieldErrors!.first : null;
  }

  /// Whether a specific field has errors.
  bool hasErrorsFor(String fieldPath) => errors.containsKey(fieldPath);

  /// All field paths that have errors.
  Iterable<String> get fieldPathsWithErrors => errors.keys;

  /// Total number of errors across all fields.
  int get totalErrorCount =>
      errors.values.fold(0, (sum, list) => sum + list.length);

  @override
  String toString() {
    if (isValid) return 'FormValidationResult.valid()';
    return 'FormValidationResult.invalid($errors)';
  }
}
