/// Collection validation rules for the Formix ecosystem.
///
/// Use this import for selective access to collection validators only.
///
/// ```dart
/// import 'package:formix_validators/collections.dart';
///
/// final validator = CollectionRules.notEmpty(error: 'Cannot be empty');
/// ```
library formix_validators.collections;

export 'package:formix_core/formix_core.dart';
export 'src/collections/collection_rules.dart';
