/// String validation rules for the Formix ecosystem.
///
/// Provides common string validators that work with any error type.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_string/formix_string.dart';
///
/// final emailValidator = Formix.all<String, String>([
///   StringRules.required(error: 'Email is required'),
///   StringRules.email(error: 'Invalid email format'),
/// ]);
/// ```
library formix_string;

export 'package:formix_core/formix_core.dart';
export 'src/string_rules.dart';
export 'src/async_string_rules.dart';
