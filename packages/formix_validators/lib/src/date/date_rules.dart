import 'package:formix_core/formix_core.dart';

/// Factory class for creating DateTime validation rules.
///
/// All rules are generic over the error type [E], so you can use
/// `String`, `enum`, sealed classes, or any custom error type.
///
/// ## Example
///
/// ```dart
/// final birthDateValidator = Validate.all<DateTime, String>([
///   DateRules.past(error: 'Birth date must be in the past'),
///   DateRules.age(18, 120, error: 'Must be 18-120 years old'),
/// ]);
/// ```
abstract final class DateRules {
  /// Validates that the date is in the past (before now).
  ///
  /// ```dart
  /// DateRules.past(error: 'Date must be in the past')
  /// ```
  static Rule<DateTime, E> past<E>({required E error}) => PredicateRule(
        predicate: (value) => value.isBefore(DateTime.now()),
        error: error,
      );

  /// Validates that the date is in the future (after now).
  ///
  /// ```dart
  /// DateRules.future(error: 'Date must be in the future')
  /// ```
  static Rule<DateTime, E> future<E>({required E error}) => PredicateRule(
        predicate: (value) => value.isAfter(DateTime.now()),
        error: error,
      );

  /// Validates that the date is before [date].
  ///
  /// ```dart
  /// DateRules.before(deadline, error: 'Must be before deadline')
  /// ```
  static Rule<DateTime, E> before<E>(DateTime date, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.isBefore(date),
        error: error,
      );

  /// Validates that the date is after [date].
  ///
  /// ```dart
  /// DateRules.after(startDate, error: 'Must be after start date')
  /// ```
  static Rule<DateTime, E> after<E>(DateTime date, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.isAfter(date),
        error: error,
      );

  /// Validates that the date is within [start] and [end] (inclusive).
  ///
  /// ```dart
  /// DateRules.range(startDate, endDate, error: 'Date out of range')
  /// ```
  static Rule<DateTime, E> range<E>(
    DateTime start,
    DateTime end, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) =>
            (value.isAfter(start) || value.isAtSameMomentAs(start)) &&
            (value.isBefore(end) || value.isAtSameMomentAs(end)),
        error: error,
      );

  /// Validates that the date falls on specific weekdays.
  ///
  /// [days] should be a list of weekday numbers (1 = Monday, 7 = Sunday).
  ///
  /// ```dart
  /// DateRules.weekday([1, 2, 3, 4, 5], error: 'Must be a weekday')
  /// ```
  static Rule<DateTime, E> weekday<E>(List<int> days, {required E error}) =>
      PredicateRule(
        predicate: (value) => days.contains(value.weekday),
        error: error,
      );

  /// Validates that the date is a business day (Monday-Friday).
  ///
  /// ```dart
  /// DateRules.businessDay(error: 'Must be a business day')
  /// ```
  static Rule<DateTime, E> businessDay<E>({required E error}) => PredicateRule(
        predicate: (value) => value.weekday >= 1 && value.weekday <= 5,
        error: error,
      );

  /// Validates that the person's age (based on birth date) is within range.
  ///
  /// ```dart
  /// DateRules.age(18, 120, error: 'Must be 18-120 years old')
  /// ```
  static Rule<DateTime, E> age<E>(int minAge, int maxAge, {required E error}) =>
      PredicateRule(
        predicate: (value) {
          final now = DateTime.now();
          final age = now.year - value.year;
          final adjustedAge =
              (now.month < value.month ||
                      (now.month == value.month && now.day < value.day))
                  ? age - 1
                  : age;
          return adjustedAge >= minAge && adjustedAge <= maxAge;
        },
        error: error,
      );

  /// Validates that the date is on the same day as [date].
  ///
  /// ```dart
  /// DateRules.sameDay(targetDate, error: 'Must be on the same day')
  /// ```
  static Rule<DateTime, E> sameDay<E>(DateTime date, {required E error}) =>
      PredicateRule(
        predicate: (value) =>
            value.year == date.year &&
            value.month == date.month &&
            value.day == date.day,
        error: error,
      );
}
