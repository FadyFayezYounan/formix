/// Number validation rules for the Formix ecosystem.
///
/// Provides validators for `num`, `int`, and `double` types.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_number/formix_number.dart';
///
/// final ageValidator = Formix.all<int, String>([
///   NumberRules.min(0, error: 'Must be non-negative'),
///   NumberRules.max(150, error: 'Invalid age'),
/// ]);
/// ```
library formix_number;

export 'package:formix_core/formix_core.dart';
export 'src/number_rules.dart';
