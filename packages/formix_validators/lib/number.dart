/// Number validation rules for the Formix ecosystem.
///
/// Use this import for selective access to number validators only.
///
/// ```dart
/// import 'package:formix_validators/number.dart';
///
/// final validator = NumberRules.range(0, 100, error: 'Out of range');
/// ```
library formix_validators.number;

export 'package:formix_core/formix_core.dart';
export 'src/number/number_rules.dart';
