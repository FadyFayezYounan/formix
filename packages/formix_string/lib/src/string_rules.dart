import 'package:formix_core/formix_core.dart';

// Common regex patterns
// Simplified email pattern - suitable for most use cases
final _emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

// RFC 5322 compliant email pattern (more strict)
// Source: https://emailregex.com/
final _emailStrictRegex = RegExp(
  r"^[a-zA-Z0-9.!#$%&'*+\/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
);

final _digitsRegex = RegExp(r'^\d+$');
final _alphaRegex = RegExp(r'^[a-zA-Z]+$');
final _alphanumericRegex = RegExp(r'^[a-zA-Z0-9]+$');

// Extended special characters pattern - includes most common special chars
final _specialCharRegex =
    RegExp(r'''[!@#$%^&*()\-_=+\[\]{};':"\\|,.<>\/?`~]''');

/// Factory class for creating string validation rules.
///
/// All rules are generic over the error type [E], so you can use
/// `String`, `enum`, sealed classes, or any custom error type.
///
/// ## Example with String Errors
///
/// ```dart
/// final validator = Formix.all<String, String>([
///   StringRules.required(error: 'Required'),
///   StringRules.email(error: 'Invalid email'),
/// ]);
/// ```
///
/// ## Example with Enum Errors
///
/// ```dart
/// enum EmailError { empty, invalidFormat }
///
/// final validator = Formix.all<String, EmailError>([
///   StringRules.required(error: EmailError.empty),
///   StringRules.email(error: EmailError.invalidFormat),
/// ]);
/// ```
abstract final class StringRules {
  /// Validates that the string is not empty.
  ///
  /// ```dart
  /// StringRules.required(error: 'Field is required')
  /// ```
  static Rule<String, E> required<E>({required E error}) =>
      PredicateRule(predicate: (value) => value.isNotEmpty, error: error);

  /// Validates that the trimmed string is not empty.
  ///
  /// ```dart
  /// StringRules.trimmedNotEmpty(error: 'Field cannot be blank')
  /// ```
  static Rule<String, E> trimmedNotEmpty<E>({required E error}) =>
      PredicateRule(
        predicate: (value) => value.trim().isNotEmpty,
        error: error,
      );

  /// Validates that the string has at least [min] characters.
  ///
  /// ```dart
  /// StringRules.minLength(8, error: 'Must be at least 8 characters')
  /// ```
  static Rule<String, E> minLength<E>(int min, {required E error}) =>
      PredicateRule(predicate: (value) => value.length >= min, error: error);

  /// Validates that the string has at most [max] characters.
  ///
  /// ```dart
  /// StringRules.maxLength(100, error: 'Must be at most 100 characters')
  /// ```
  static Rule<String, E> maxLength<E>(int max, {required E error}) =>
      PredicateRule(predicate: (value) => value.length <= max, error: error);

  /// Validates that the string length is within [min] and [max] (inclusive).
  ///
  /// ```dart
  /// StringRules.lengthRange(3, 20, error: 'Must be 3-20 characters')
  /// ```
  static Rule<String, E> lengthRange<E>(int min, int max, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.length >= min && value.length <= max,
        error: error,
      );

  /// Validates that the string is a valid email format.
  ///
  /// Uses a simplified email pattern suitable for most use cases.
  /// For RFC 5322 strict compliance, use [emailStrict].
  ///
  /// ```dart
  /// StringRules.email(error: 'Invalid email format')
  /// ```
  static Rule<String, E> email<E>({required E error}) => PredicateRule(
        predicate: (value) => _emailRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string is a valid email format (strict RFC 5322).
  ///
  /// Uses a more comprehensive regex pattern that adheres to RFC 5322.
  /// This is stricter than [email] and handles edge cases better.
  ///
  /// ```dart
  /// StringRules.emailStrict(error: 'Invalid email format')
  /// ```
  static Rule<String, E> emailStrict<E>({required E error}) => PredicateRule(
        predicate: (value) => _emailStrictRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string matches the given [pattern].
  ///
  /// ```dart
  /// StringRules.matches(
  ///   RegExp(r'^[a-zA-Z0-9_]+$'),
  ///   error: 'Only alphanumeric and underscore allowed',
  /// )
  /// ```
  static Rule<String, E> matches<E>(RegExp pattern, {required E error}) =>
      PredicateRule(
        predicate: (value) => pattern.hasMatch(value),
        error: error,
      );

  /// Validates that the string starts with [prefix].
  ///
  /// ```dart
  /// StringRules.startsWith('+', error: 'Must start with +')
  /// ```
  static Rule<String, E> startsWith<E>(String prefix, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.startsWith(prefix),
        error: error,
      );

  /// Validates that the string ends with [suffix].
  ///
  /// ```dart
  /// StringRules.endsWith('.com', error: 'Must end with .com')
  /// ```
  static Rule<String, E> endsWith<E>(String suffix, {required E error}) =>
      PredicateRule(predicate: (value) => value.endsWith(suffix), error: error);

  /// Validates that the string contains [substring].
  ///
  /// ```dart
  /// StringRules.contains('@', error: 'Must contain @')
  /// ```
  static Rule<String, E> contains<E>(String substring, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.contains(substring),
        error: error,
      );

  /// Validates that the string equals [expected].
  ///
  /// Useful for password confirmation fields.
  ///
  /// ```dart
  /// StringRules.equals(password, error: 'Passwords must match')
  /// ```
  static Rule<String, E> equals<E>(String expected, {required E error}) =>
      PredicateRule(predicate: (value) => value == expected, error: error);

  /// Validates that the string equals [expected] (case-insensitive).
  ///
  /// ```dart
  /// StringRules.equalsIgnoreCase('yes', error: 'Must be "yes"')
  /// ```
  static Rule<String, E> equalsIgnoreCase<E>(
    String expected, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => value.toLowerCase() == expected.toLowerCase(),
        error: error,
      );

  /// Validates that the string is a valid URL.
  ///
  /// Requires both scheme (http/https) and authority (domain).
  ///
  /// ```dart
  /// StringRules.url(error: 'Invalid URL')
  /// ```
  static Rule<String, E> url<E>({required E error}) => PredicateRule(
        predicate: (value) {
          try {
            final uri = Uri.parse(value);
            return uri.hasScheme && uri.hasAuthority;
          } catch (_) {
            return false;
          }
        },
        error: error,
      );

  /// Validates that the string is a valid URL with specified schemes.
  ///
  /// By default, only allows http and https schemes.
  ///
  /// ```dart
  /// StringRules.urlWithScheme(
  ///   error: 'Invalid URL',
  ///   allowedSchemes: ['http', 'https', 'ftp'],
  /// )
  /// ```
  static Rule<String, E> urlWithScheme<E>({
    required E error,
    List<String> allowedSchemes = const ['http', 'https'],
  }) =>
      PredicateRule(
        predicate: (value) {
          try {
            final uri = Uri.parse(value);
            return uri.hasScheme &&
                uri.hasAuthority &&
                allowedSchemes.contains(uri.scheme.toLowerCase());
          } catch (_) {
            return false;
          }
        },
        error: error,
      );

  /// Validates that the string is a valid relative URL.
  ///
  /// Allows URLs without scheme, useful for internal links.
  ///
  /// ```dart
  /// StringRules.urlRelative(error: 'Invalid relative URL')
  /// ```
  static Rule<String, E> urlRelative<E>({required E error}) => PredicateRule(
        predicate: (value) {
          try {
            final uri = Uri.parse(value);
            // Valid if it can be parsed (allows relative paths)
            return uri.path.isNotEmpty || uri.hasAuthority;
          } catch (_) {
            return false;
          }
        },
        error: error,
      );

  /// Validates that the string contains only digits.
  ///
  /// ```dart
  /// StringRules.digits(error: 'Must contain only digits')
  /// ```
  static Rule<String, E> digits<E>({required E error}) => PredicateRule(
        predicate: (value) => _digitsRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string contains only letters.
  ///
  /// ```dart
  /// StringRules.alpha(error: 'Must contain only letters')
  /// ```
  static Rule<String, E> alpha<E>({required E error}) => PredicateRule(
        predicate: (value) => _alphaRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string contains only letters and digits.
  ///
  /// ```dart
  /// StringRules.alphanumeric(error: 'Must be alphanumeric')
  /// ```
  static Rule<String, E> alphanumeric<E>({required E error}) => PredicateRule(
        predicate: (value) => _alphanumericRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string contains at least one uppercase letter.
  ///
  /// ```dart
  /// StringRules.hasUppercase(error: 'Must contain uppercase letter')
  /// ```
  static Rule<String, E> hasUppercase<E>({required E error}) => PredicateRule(
        predicate: (value) => value.contains(RegExp(r'[A-Z]')),
        error: error,
      );

  /// Validates that the string contains at least one lowercase letter.
  ///
  /// ```dart
  /// StringRules.hasLowercase(error: 'Must contain lowercase letter')
  /// ```
  static Rule<String, E> hasLowercase<E>({required E error}) => PredicateRule(
        predicate: (value) => value.contains(RegExp(r'[a-z]')),
        error: error,
      );

  /// Validates that the string contains at least one digit.
  ///
  /// ```dart
  /// StringRules.hasDigit(error: 'Must contain a digit')
  /// ```
  static Rule<String, E> hasDigit<E>({required E error}) => PredicateRule(
        predicate: (value) => value.contains(RegExp(r'\d')),
        error: error,
      );

  /// Validates that the string contains at least one special character.
  ///
  /// Uses an extended set of special characters including:
  /// ! @ # $ % ^ & * ( ) - _ = + [ ] { } ; ' : " \\ | , . < > / ? ` ~
  ///
  /// For custom special characters, use [hasSpecialCharCustom].
  ///
  /// ```dart
  /// StringRules.hasSpecialChar(error: 'Must contain special character')
  /// ```
  static Rule<String, E> hasSpecialChar<E>({required E error}) => PredicateRule(
        predicate: (value) => _specialCharRegex.hasMatch(value),
        error: error,
      );

  /// Validates that the string contains at least one character matching [pattern].
  ///
  /// Allows custom definition of what constitutes a special character.
  ///
  /// ```dart
  /// StringRules.hasSpecialCharCustom(
  ///   pattern: r'[!@#$]',
  ///   error: 'Must contain !, @, # or $',
  /// )
  /// ```
  static Rule<String, E> hasSpecialCharCustom<E>({
    required String pattern,
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => value.contains(RegExp(pattern)),
        error: error,
      );
}
