import 'package:formix_core/formix_core.dart';

/// Configuration for validating a single field within a form.
///
/// ## Example
///
/// ```dart
/// final emailField = FieldValidator<RegistrationForm, String, String>(
///   getValue: (form) => form.email,
///   validators: [
///     StringRules.required(error: 'Required'),
///     StringRules.email(error: 'Invalid email'),
///   ],
/// );
/// ```
class FieldValidator<TForm, TField, E> {
  /// Function to extract the field value from the form.
  final TField Function(TForm form) getValue;

  /// Validators to apply to this field.
  final List<Formix<TField, E>> validators;

  /// Whether this field is optional (skips validation if empty).
  final bool isOptional;

  /// Custom empty check for optional fields.
  final bool Function(TField value)? isEmpty;

  /// Creates a field validator.
  ///
  /// - [getValue]: Function to extract the field value from the form.
  /// - [validators]: List of validators to apply.
  /// - [isOptional]: If true, skips validation when field is empty.
  /// - [isEmpty]: Custom empty check (defaults to checking for empty strings/collections).
  const FieldValidator({
    required this.getValue,
    required this.validators,
    this.isOptional = false,
    this.isEmpty,
  });

  /// Validates this field using the form data.
  List<E> validate(TForm form) {
    final value = getValue(form);

    // Check if optional and empty
    if (isOptional && _isValueEmpty(value)) {
      return [];
    }

    // Run all validators and collect errors
    final errors = <E>[];
    for (final validator in validators) {
      final result = validator.validate(value);
      if (result.isInvalid) {
        errors.addAll(result.errors);
      }
    }
    return errors;
  }

  bool _isValueEmpty(TField value) {
    if (isEmpty != null) {
      return isEmpty!(value);
    }

    // Default empty checks
    if (value == null) return true;
    if (value is String) return value.isEmpty;
    if (value is Iterable) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    return false;
  }
}
