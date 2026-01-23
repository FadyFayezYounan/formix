/// Generic, type-safe validation engine for Dart.
///
/// This is the core package of the Formix ecosystem, providing:
/// - [Formix] - The base abstraction for all validators
/// - [ValidationResult] - Immutable result type (Valid/Invalid)
/// - [Rule] - Single validation rule abstraction
/// - Composition utilities (all, any, andThen, when, etc.)
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_core/formix_core.dart';
///
/// // Create a simple rule
/// final notEmpty = PredicateRule<String, String>(
///   predicate: (value) => value.isNotEmpty,
///   error: 'Cannot be empty',
/// );
///
/// // Use it
/// final result = notEmpty.validate('hello');
/// switch (result) {
///   case Valid(:final value):
///     print('Valid: $value');
///   case Invalid(:final error):
///     print('Error: $error');
/// }
/// ```
library formix_core;

export 'src/formix.dart';
export 'src/validation_result.dart';
export 'src/rule.dart';
export 'src/composite/all_of.dart';
export 'src/composite/any_of.dart';
export 'src/composite/cache_strategy.dart';
export 'src/composite/cached.dart';
export 'src/composite/chain.dart';
export 'src/composite/conditional.dart';
export 'src/composite/lazy.dart';
export 'src/composite/optional.dart';
export 'src/composite/transform.dart';
export 'src/error_message_formatter.dart';
export 'src/extensions.dart';
