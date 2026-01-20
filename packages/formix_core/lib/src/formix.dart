import 'validation_result.dart';

/// The root abstraction for all validators in the Formix ecosystem.
///
/// [T] is the type of value being validated.
/// [E] is the error type (user-defined: String, enum, sealed class, etc.).
///
/// ## Creating a Validator
///
/// Extend this class to create custom validators:
///
/// ```dart
/// class MyValidator extends Formix<String, String> {
///   @override
///   ValidationResult<String, String> validate(String value) {
///     if (value.isEmpty) {
///       return const Invalid('Cannot be empty');
///     }
///     return Valid(value);
///   }
/// }
/// ```
///
/// ## Using Built-in Composition
///
/// Use the static factory methods for common patterns:
///
/// ```dart
/// final validator = Formix.all<String, String>([
///   rule1,
///   rule2,
/// ]);
/// ```
abstract class Formix<T, E> {
  /// Creates a [Formix] instance.
  const Formix();

  /// Validates [value] and returns a [ValidationResult].
  ///
  /// Returns [Valid] if the value passes validation,
  /// or [Invalid]/[InvalidAll] if it fails.
  ValidationResult<T, E> validate(T value);
}
