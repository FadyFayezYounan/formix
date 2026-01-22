/// Flutter adapters for the Formix validation ecosystem.
///
/// Provides seamless integration with `TextFormField.validator`.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_flutter/formix_flutter.dart';
/// import 'package:formix_string/formix_string.dart';
///
/// final emailValidator = Formix.all<String, String>([
///   StringRules.required(error: 'Required'),
///   StringRules.email(error: 'Invalid email'),
/// ]);
///
/// TextFormField(
///   validator: emailValidator.toFieldValidator(),
/// )
/// ```
library formix_flutter;

export 'package:formix_core/formix_core.dart';
export 'src/field_validator.dart';
export 'src/null_policy.dart';
export 'src/form_controller.dart';
export 'src/field_controller.dart';
export 'src/formix_form.dart';
export 'src/formix_field.dart';
