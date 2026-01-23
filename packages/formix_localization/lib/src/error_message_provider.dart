import 'locale.dart';

/// Interface for providing localized error messages.
///
/// Implement this to create custom error message providers.
///
/// ## Example
///
/// ```dart
/// class MyErrorProvider implements ErrorMessageProvider<ValidationError> {
///   @override
///   String getMessage(
///     ValidationError error, {
///     Locale? locale,
///     Map<String, dynamic>? params,
///   }) {
///     // Return localized message based on error and locale
///     return switch (error) {
///       ValidationError.required => 'This field is required',
///       ValidationError.email => 'Invalid email format',
///       // ...
///     };
///   }
/// }
/// ```
abstract class ErrorMessageProvider<E> {
  /// Gets the localized error message for the given error.
  ///
  /// - [error]: The error to get the message for.
  /// - [locale]: The locale to use for localization.
  /// - [params]: Optional parameters for message interpolation.
  String getMessage(
    E error, {
    Locale? locale,
    Map<String, dynamic>? params,
  });
}

/// A simple error message provider using a map of error to message.
///
/// ## Example
///
/// ```dart
/// final provider = SimpleErrorProvider<ValidationError>({
///   ValidationError.required: 'This field is required',
///   ValidationError.email: 'Invalid email format',
/// });
/// ```
class SimpleErrorProvider<E> implements ErrorMessageProvider<E> {
  /// Map of error to message.
  final Map<E, String> messages;

  /// Default message for errors not in the map.
  final String defaultMessage;

  /// Creates a simple error provider.
  const SimpleErrorProvider(
    this.messages, {
    this.defaultMessage = 'Validation error',
  });

  @override
  String getMessage(
    E error, {
    Locale? locale,
    Map<String, dynamic>? params,
  }) {
    final template = messages[error] ?? defaultMessage;
    return _interpolate(template, params);
  }

  String _interpolate(String template, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return template;

    var result = template;
    for (final entry in params.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value.toString());
    }
    return result;
  }
}
