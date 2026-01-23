import 'field_validator.dart';
import 'cross_field_rules.dart';
import 'form_validation_result.dart';

/// Validates an entire form model.
///
/// Combines field-level validation with cross-field validation rules.
///
/// ## Example
///
/// ```dart
/// class RegistrationForm {
///   final String email;
///   final String password;
///   final String confirmPassword;
///
///   RegistrationForm({
///     required this.email,
///     required this.password,
///     required this.confirmPassword,
///   });
/// }
///
/// final validator = FormValidator<RegistrationForm, String>(
///   fields: {
///     'email': FieldValidator(
///       getValue: (form) => form.email,
///       validators: [
///         StringRules.required(error: 'Required'),
///         StringRules.email(error: 'Invalid email'),
///       ],
///     ),
///     'password': FieldValidator(
///       getValue: (form) => form.password,
///       validators: [
///         StringRules.required(error: 'Required'),
///         StringRules.minLength(8, error: 'Min 8 characters'),
///       ],
///     ),
///     'confirmPassword': FieldValidator(
///       getValue: (form) => form.confirmPassword,
///       validators: [
///         StringRules.required(error: 'Required'),
///       ],
///     ),
///   },
///   crossFieldValidators: [
///     CrossFieldRule.mustMatch(
///       field1Path: 'password',
///       field2Path: 'confirmPassword',
///       getField1: (form) => form.password,
///       getField2: (form) => form.confirmPassword,
///       error: 'Passwords must match',
///     ),
///   ],
/// );
///
/// final result = validator.validate(form);
/// if (result.isValid) {
///   submitForm(form);
/// } else {
///   showErrors(result.errors);
/// }
/// ```
class FormValidator<TForm, E> {
  /// Field validators mapped by field path.
  final Map<String, FieldValidator<TForm, dynamic, E>> fields;

  /// Cross-field validation rules.
  final List<CrossFieldRule<TForm, E>> crossFieldValidators;

  /// Whether to continue validating after first error.
  ///
  /// If false, stops at first error per field (fail-fast).
  /// If true, collects all errors for each field.
  final bool collectAllErrors;

  /// Creates a form validator.
  ///
  /// - [fields]: Map of field path to field validator.
  /// - [crossFieldValidators]: List of cross-field validation rules.
  /// - [collectAllErrors]: Whether to collect all errors (default: true).
  const FormValidator({
    required this.fields,
    this.crossFieldValidators = const [],
    this.collectAllErrors = true,
  });

  /// Validates the form and returns the result.
  FormValidationResult<E> validate(TForm form) {
    final errors = <String, List<E>>{};

    // Validate individual fields
    for (final entry in fields.entries) {
      final fieldPath = entry.key;
      final fieldValidator = entry.value;

      final fieldErrors = fieldValidator.validate(form);
      if (fieldErrors.isNotEmpty) {
        if (collectAllErrors) {
          errors[fieldPath] = fieldErrors;
        } else {
          errors[fieldPath] = [fieldErrors.first];
        }
      }
    }

    // Run cross-field validations
    for (final rule in crossFieldValidators) {
      final crossErrors = rule.validate(form);
      for (final entry in crossErrors.entries) {
        final existingErrors = errors[entry.key] ?? [];
        if (collectAllErrors) {
          errors[entry.key] = [...existingErrors, ...entry.value];
        } else if (existingErrors.isEmpty) {
          errors[entry.key] = [entry.value.first];
        }
      }
    }

    if (errors.isEmpty) {
      return const FormValidationResult.valid();
    }
    return FormValidationResult.invalid(errors);
  }

  /// Validates a single field and returns its errors.
  List<E> validateField(TForm form, String fieldPath) {
    final fieldValidator = fields[fieldPath];
    if (fieldValidator == null) {
      return [];
    }
    return fieldValidator.validate(form);
  }

  /// Checks if the form would be valid without actually collecting errors.
  bool isValid(TForm form) => validate(form).isValid;
}
