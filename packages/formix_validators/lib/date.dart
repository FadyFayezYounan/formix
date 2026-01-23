/// DateTime validation rules for the Formix ecosystem.
///
/// Use this import for selective access to date validators only.
///
/// ```dart
/// import 'package:formix_validators/date.dart';
///
/// final validator = DateRules.past(error: 'Must be in the past');
/// ```
library formix_validators.date;

export 'package:formix_core/formix_core.dart';
export 'src/date/date_rules.dart';
