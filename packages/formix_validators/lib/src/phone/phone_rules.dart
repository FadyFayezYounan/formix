import 'package:formix_core/formix_core.dart';

// Common phone regex patterns
final _e164Regex = RegExp(r'^\+[1-9]\d{1,14}$');
final _usPhoneRegex = RegExp(r'^(\+1)?[2-9]\d{2}[2-9]\d{6}$');

/// Factory class for creating phone number validation rules.
///
/// Provides basic phone number validation. For comprehensive international
/// phone validation, consider using a dedicated library like `phone_number`.
///
/// ## Example
///
/// ```dart
/// final phoneValidator = PhoneRules.international(
///   error: 'Invalid phone number',
/// );
/// ```
abstract final class PhoneRules {
  /// Validates that the phone number is in E.164 international format.
  ///
  /// E.164 format: +[country code][subscriber number]
  /// Example: +14155552671
  ///
  /// ```dart
  /// PhoneRules.international(error: 'Invalid phone number')
  /// ```
  static Rule<String, E> international<E>({required E error}) => PredicateRule(
        predicate: (value) => _e164Regex.hasMatch(value.replaceAll(' ', '')),
        error: error,
      );

  /// Validates that the phone number is a valid US phone number.
  ///
  /// Accepts formats with or without +1 country code.
  ///
  /// ```dart
  /// PhoneRules.us(error: 'Invalid US phone number')
  /// ```
  static Rule<String, E> us<E>({required E error}) => PredicateRule(
        predicate: (value) {
          final cleaned = value.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
          return _usPhoneRegex.hasMatch(cleaned);
        },
        error: error,
      );

  /// Validates the phone number against a custom pattern.
  ///
  /// Use this for country-specific validation when built-in rules
  /// don't cover your needs.
  ///
  /// ```dart
  /// PhoneRules.matches(
  ///   RegExp(r'^\+44\d{10}$'),
  ///   error: 'Invalid UK phone number',
  /// )
  /// ```
  static Rule<String, E> matches<E>(RegExp pattern, {required E error}) =>
      PredicateRule(
        predicate: (value) => pattern.hasMatch(value.replaceAll(' ', '')),
        error: error,
      );

  /// Validates that the phone number has at least [min] digits.
  ///
  /// ```dart
  /// PhoneRules.minDigits(10, error: 'Phone number too short')
  /// ```
  static Rule<String, E> minDigits<E>(int min, {required E error}) =>
      PredicateRule(
        predicate: (value) {
          final digits = value.replaceAll(RegExp(r'\D'), '');
          return digits.length >= min;
        },
        error: error,
      );

  /// Validates that the phone number has at most [max] digits.
  ///
  /// ```dart
  /// PhoneRules.maxDigits(15, error: 'Phone number too long')
  /// ```
  static Rule<String, E> maxDigits<E>(int max, {required E error}) =>
      PredicateRule(
        predicate: (value) {
          final digits = value.replaceAll(RegExp(r'\D'), '');
          return digits.length <= max;
        },
        error: error,
      );
}
