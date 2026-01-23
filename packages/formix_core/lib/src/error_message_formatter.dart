/// Formats validation errors into user-facing messages.
///
/// Implement this to provide reusable error formatting logic.
///
/// ## Example
///
/// ```dart
/// enum AuthError { empty, invalidEmail }
///
/// class AuthErrorFormatter extends ErrorMessageFormatter<AuthError> {
///   const AuthErrorFormatter();
///
///   @override
///   String format(AuthError error) {
///     return switch (error) {
///       AuthError.empty => 'Email is required',
///       AuthError.invalidEmail => 'Invalid email address',
///     };
///   }
/// }
/// ```
abstract class ErrorMessageFormatter<E> {
  /// Creates an error message formatter.
  const ErrorMessageFormatter();

  /// Returns the user-facing message for [error].
  String format(E error);
}
