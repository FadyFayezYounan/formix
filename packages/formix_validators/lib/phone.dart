/// Phone number validation rules for the Formix ecosystem.
///
/// Use this import for selective access to phone validators only.
///
/// ```dart
/// import 'package:formix_validators/phone.dart';
///
/// final validator = PhoneRules.international(error: 'Invalid phone');
/// ```
library formix_validators.phone;

export 'package:formix_core/formix_core.dart';
export 'src/phone/phone_rules.dart';
