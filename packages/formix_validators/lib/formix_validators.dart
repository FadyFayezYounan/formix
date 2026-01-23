/// Consolidated validation rules for the Formix ecosystem.
///
/// This package provides all built-in validators for common types:
/// - **String**: email, minLength, maxLength, url, patterns, etc.
/// - **Number**: min, max, range, positive, negative, etc.
/// - **Date**: past, future, range, age, businessDay, etc.
/// - **Collections**: minLength, maxLength, unique, contains, etc.
/// - **Phone**: international (E.164), US format, custom patterns
/// - **File**: maxSize, extension, mimeType, imageOnly, etc.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_validators/formix_validators.dart';
///
/// // String validation
/// final emailValidator = Validate.all<String, String>([
///   StringRules.required(error: 'Email is required'),
///   StringRules.email(error: 'Invalid email format'),
/// ]);
///
/// // Number validation
/// final ageValidator = Validate.all<int, String>([
///   NumberRules.min(0, error: 'Must be non-negative'),
///   NumberRules.max(150, error: 'Invalid age'),
/// ]);
///
/// // Date validation
/// final birthDateValidator = Validate.all<DateTime, String>([
///   DateRules.past(error: 'Must be in the past'),
///   DateRules.age(18, 120, error: 'Must be 18-120 years old'),
/// ]);
///
/// // Collection validation
/// final tagsValidator = Validate.all<List<String>, String>([
///   CollectionRules.minLength(1, error: 'At least one tag'),
///   CollectionRules.unique(error: 'No duplicates'),
/// ]);
/// ```
///
/// ## Selective Imports
///
/// You can also import only the validators you need:
///
/// ```dart
/// // Only string validators
/// import 'package:formix_validators/string.dart';
///
/// // Only number validators
/// import 'package:formix_validators/number.dart';
///
/// // Only date validators
/// import 'package:formix_validators/date.dart';
///
/// // Only collection validators
/// import 'package:formix_validators/collections.dart';
///
/// // Only phone validators
/// import 'package:formix_validators/phone.dart';
///
/// // Only file validators
/// import 'package:formix_validators/file.dart';
/// ```
library formix_validators;

// Re-export formix_core for convenience
export 'package:formix_core/formix_core.dart';

// Export all validators
export 'src/string/string_rules.dart';
export 'src/number/number_rules.dart';
export 'src/date/date_rules.dart';
export 'src/collections/collection_rules.dart';
export 'src/phone/phone_rules.dart';
export 'src/file/file_rules.dart';
