/// File validation rules for the Formix ecosystem.
///
/// Use this import for selective access to file validators only.
///
/// ```dart
/// import 'package:formix_validators/file.dart';
///
/// final validator = FileRules.maxSize(5 * 1024 * 1024, error: 'Max 5MB');
/// ```
library formix_validators.file;

export 'package:formix_core/formix_core.dart';
export 'src/file/file_rules.dart';
