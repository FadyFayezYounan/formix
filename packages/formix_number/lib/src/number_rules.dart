import 'package:formix_core/formix_core.dart';

/// Factory class for creating number validation rules.
///
/// All rules are generic over the number type [T] (num, int, double)
/// and error type [E], so you can use any error type.
///
/// ## Example with num
///
/// ```dart
/// final priceValidator = Formix.all<num, String>([
///   NumberRules.min(0, error: 'Must be non-negative'),
///   NumberRules.max(1000000, error: 'Price too high'),
/// ]);
/// ```
///
/// ## Example with int
///
/// ```dart
/// final ageValidator = Formix.all<int, String>([
///   NumberRules.range(0, 150, error: 'Invalid age'),
/// ]);
/// ```
abstract final class NumberRules {
  /// Validates that the number is at least [min].
  ///
  /// ```dart
  /// NumberRules.min(0, error: 'Must be non-negative')
  /// ```
  static Rule<T, E> min<T extends num, E>(T min, {required E error}) =>
      PredicateRule(predicate: (value) => value >= min, error: error);

  /// Validates that the number is at most [max].
  ///
  /// ```dart
  /// NumberRules.max(100, error: 'Must be at most 100')
  /// ```
  static Rule<T, E> max<T extends num, E>(T max, {required E error}) =>
      PredicateRule(predicate: (value) => value <= max, error: error);

  /// Validates that the number is within [min] and [max] (inclusive).
  ///
  /// ```dart
  /// NumberRules.range(1, 100, error: 'Must be 1-100')
  /// ```
  static Rule<T, E> range<T extends num, E>(T min, T max, {required E error}) =>
      PredicateRule(
        predicate: (value) => value >= min && value <= max,
        error: error,
      );

  /// Validates that the number is greater than [threshold].
  ///
  /// ```dart
  /// NumberRules.greaterThan(0, error: 'Must be positive')
  /// ```
  static Rule<T, E> greaterThan<T extends num, E>(
    T threshold, {
    required E error,
  }) => PredicateRule(predicate: (value) => value > threshold, error: error);

  /// Validates that the number is less than [threshold].
  ///
  /// ```dart
  /// NumberRules.lessThan(100, error: 'Must be less than 100')
  /// ```
  static Rule<T, E> lessThan<T extends num, E>(
    T threshold, {
    required E error,
  }) => PredicateRule(predicate: (value) => value < threshold, error: error);

  /// Validates that the number is positive (> 0).
  ///
  /// ```dart
  /// NumberRules.positive(error: 'Must be positive')
  /// ```
  static Rule<T, E> positive<T extends num, E>({required E error}) =>
      PredicateRule(predicate: (value) => value > 0, error: error);

  /// Validates that the number is non-negative (>= 0).
  ///
  /// ```dart
  /// NumberRules.nonNegative(error: 'Cannot be negative')
  /// ```
  static Rule<T, E> nonNegative<T extends num, E>({required E error}) =>
      PredicateRule(predicate: (value) => value >= 0, error: error);

  /// Validates that the number is negative (< 0).
  ///
  /// ```dart
  /// NumberRules.negative(error: 'Must be negative')
  /// ```
  static Rule<T, E> negative<T extends num, E>({required E error}) =>
      PredicateRule(predicate: (value) => value < 0, error: error);

  /// Validates that the number is non-positive (<= 0).
  ///
  /// ```dart
  /// NumberRules.nonPositive(error: 'Must be non-positive')
  /// ```
  static Rule<T, E> nonPositive<T extends num, E>({required E error}) =>
      PredicateRule(predicate: (value) => value <= 0, error: error);

  /// Validates that the number equals [expected].
  ///
  /// ```dart
  /// NumberRules.equals(42, error: 'Must be 42')
  /// ```
  static Rule<T, E> equals<T extends num, E>(T expected, {required E error}) =>
      PredicateRule(predicate: (value) => value == expected, error: error);

  /// Validates that the number is not equal to [value].
  ///
  /// ```dart
  /// NumberRules.notEquals(0, error: 'Cannot be zero')
  /// ```
  static Rule<T, E> notEquals<T extends num, E>(T value, {required E error}) =>
      PredicateRule(predicate: (v) => v != value, error: error);

  /// Validates that the number is an integer (no decimal part).
  ///
  /// Works with num and double types.
  ///
  /// ```dart
  /// NumberRules.isInteger(error: 'Must be a whole number')
  /// ```
  static Rule<num, E> isInteger<E>({required E error}) =>
      PredicateRule(predicate: (value) => value == value.toInt(), error: error);

  /// Validates that the number is finite (not infinite or NaN).
  ///
  /// ```dart
  /// NumberRules.isFinite(error: 'Must be a finite number')
  /// ```
  static Rule<T, E> isFinite<T extends num, E>({required E error}) =>
      PredicateRule(predicate: (value) => value.isFinite, error: error);

  /// Validates that the number is not NaN.
  ///
  /// ```dart
  /// NumberRules.isNotNaN(error: 'Invalid number')
  /// ```
  static Rule<double, E> isNotNaN<E>({required E error}) =>
      PredicateRule(predicate: (value) => !value.isNaN, error: error);

  /// Validates that the number is divisible by [divisor].
  ///
  /// ```dart
  /// NumberRules.divisibleBy(5, error: 'Must be divisible by 5')
  /// ```
  static Rule<T, E> divisibleBy<T extends num, E>(
    num divisor, {
    required E error,
  }) => PredicateRule(predicate: (value) => value % divisor == 0, error: error);

  /// Validates that the number is even.
  ///
  /// ```dart
  /// NumberRules.even(error: 'Must be even')
  /// ```
  static Rule<int, E> even<E>({required E error}) =>
      PredicateRule(predicate: (value) => value.isEven, error: error);

  /// Validates that the number is odd.
  ///
  /// ```dart
  /// NumberRules.odd(error: 'Must be odd')
  /// ```
  static Rule<int, E> odd<E>({required E error}) =>
      PredicateRule(predicate: (value) => value.isOdd, error: error);

  /// Validates that the number has at most [places] decimal places.
  ///
  /// ```dart
  /// NumberRules.maxDecimalPlaces(2, error: 'Max 2 decimal places')
  /// ```
  static Rule<double, E> maxDecimalPlaces<E>(int places, {required E error}) =>
      PredicateRule(
        predicate: (value) {
          final str = value.toString();
          final dotIndex = str.indexOf('.');
          if (dotIndex == -1) return true;
          return str.length - dotIndex - 1 <= places;
        },
        error: error,
      );
}
