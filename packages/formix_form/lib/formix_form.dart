/// Form-level validation support for the Formix ecosystem.
///
/// This package provides form-level validation capabilities including:
/// - `FormValidator` for validating entire form models
/// - Cross-field validation rules
/// - Field path system for nested error reporting
/// - Conditional field validation
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_form/formix_form.dart';
///
/// class RegistrationForm {
///   final String password;
///   final String confirmPassword;
///   final DateTime birthDate;
///
///   RegistrationForm({
///     required this.password,
///     required this.confirmPassword,
///     required this.birthDate,
///   });
/// }
///
/// final formValidator = FormValidator<RegistrationForm, String>(
///   fields: {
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
///       field1: 'password',
///       field2: 'confirmPassword',
///       error: 'Passwords must match',
///     ),
///   ],
/// );
///
/// final result = formValidator.validate(registrationForm);
/// ```
library formix_form;

export 'package:formix_core/formix_core.dart';
export 'src/form_validator.dart';
export 'src/field_validator.dart';
export 'src/cross_field_rules.dart';
export 'src/form_validation_result.dart';
