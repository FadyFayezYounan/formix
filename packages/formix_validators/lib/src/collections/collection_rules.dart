import 'package:formix_core/formix_core.dart';

/// Factory class for creating collection validation rules.
///
/// Works with `List`, `Set`, `Iterable`, and other collection types.
///
/// ## Example
///
/// ```dart
/// final tagsValidator = Validate.all<List<String>, String>([
///   CollectionRules.minLength(1, error: 'At least one tag required'),
///   CollectionRules.maxLength(5, error: 'Maximum 5 tags'),
///   CollectionRules.unique(error: 'Duplicate tags not allowed'),
/// ]);
/// ```
abstract final class CollectionRules {
  /// Validates that the collection has at least [min] items.
  ///
  /// ```dart
  /// CollectionRules.minLength(1, error: 'At least one item required')
  /// ```
  static Rule<Iterable<T>, E> minLength<T, E>(int min, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.length >= min,
        error: error,
      );

  /// Validates that the collection has at most [max] items.
  ///
  /// ```dart
  /// CollectionRules.maxLength(10, error: 'Maximum 10 items')
  /// ```
  static Rule<Iterable<T>, E> maxLength<T, E>(int max, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.length <= max,
        error: error,
      );

  /// Validates that the collection length is within [min] and [max] (inclusive).
  ///
  /// ```dart
  /// CollectionRules.lengthRange(1, 5, error: 'Must have 1-5 items')
  /// ```
  static Rule<Iterable<T>, E> lengthRange<T, E>(
    int min,
    int max, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => value.length >= min && value.length <= max,
        error: error,
      );

  /// Validates that the collection is not empty.
  ///
  /// ```dart
  /// CollectionRules.notEmpty(error: 'Cannot be empty')
  /// ```
  static Rule<Iterable<T>, E> notEmpty<T, E>({required E error}) =>
      PredicateRule(
        predicate: (value) => value.isNotEmpty,
        error: error,
      );

  /// Validates that the collection has no duplicate items.
  ///
  /// ```dart
  /// CollectionRules.unique(error: 'Duplicate items not allowed')
  /// ```
  static Rule<Iterable<T>, E> unique<T, E>({required E error}) => PredicateRule(
        predicate: (value) => value.toSet().length == value.length,
        error: error,
      );

  /// Validates that the collection has no duplicate items based on [selector].
  ///
  /// ```dart
  /// CollectionRules.uniqueBy((user) => user.email, error: 'Duplicate emails')
  /// ```
  static Rule<Iterable<T>, E> uniqueBy<T, K, E>(
    K Function(T) selector, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) {
          final keys = value.map(selector).toSet();
          return keys.length == value.length;
        },
        error: error,
      );

  /// Validates that the collection contains [item].
  ///
  /// ```dart
  /// CollectionRules.contains('admin', error: 'Must include admin')
  /// ```
  static Rule<Iterable<T>, E> contains<T, E>(T item, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.contains(item),
        error: error,
      );

  /// Validates that the collection does not contain [item].
  ///
  /// ```dart
  /// CollectionRules.notContains('banned', error: 'Banned item not allowed')
  /// ```
  static Rule<Iterable<T>, E> notContains<T, E>(T item, {required E error}) =>
      PredicateRule(
        predicate: (value) => !value.contains(item),
        error: error,
      );

  /// Validates that all items match the [predicate].
  ///
  /// ```dart
  /// CollectionRules.all((tag) => tag.length >= 3, error: 'Tags must be 3+ chars')
  /// ```
  static Rule<Iterable<T>, E> all<T, E>(
    bool Function(T) predicate, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => value.every(predicate),
        error: error,
      );

  /// Validates that at least one item matches the [predicate].
  ///
  /// ```dart
  /// CollectionRules.any((role) => role == 'admin', error: 'Need admin role')
  /// ```
  static Rule<Iterable<T>, E> any<T, E>(
    bool Function(T) predicate, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => value.any(predicate),
        error: error,
      );

  /// Validates that no items match the [predicate].
  ///
  /// ```dart
  /// CollectionRules.none((item) => item.isEmpty, error: 'No empty items allowed')
  /// ```
  static Rule<Iterable<T>, E> none<T, E>(
    bool Function(T) predicate, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => !value.any(predicate),
        error: error,
      );
}

/// Factory class for creating Map validation rules.
///
/// ## Example
///
/// ```dart
/// final settingsValidator = Validate.all<Map<String, dynamic>, String>([
///   MapRules.hasKeys(['theme', 'language'], error: 'Missing settings'),
///   MapRules.maxSize(20, error: 'Too many settings'),
/// ]);
/// ```
abstract final class MapRules {
  /// Validates that the map contains [key].
  ///
  /// ```dart
  /// MapRules.hasKey('id', error: 'Missing id')
  /// ```
  static Rule<Map<K, V>, E> hasKey<K, V, E>(K key, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.containsKey(key),
        error: error,
      );

  /// Validates that the map contains all [keys].
  ///
  /// ```dart
  /// MapRules.hasKeys(['id', 'name'], error: 'Missing required keys')
  /// ```
  static Rule<Map<K, V>, E> hasKeys<K, V, E>(
    Iterable<K> keys, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) => keys.every(value.containsKey),
        error: error,
      );

  /// Validates that the map is not empty.
  ///
  /// ```dart
  /// MapRules.notEmpty(error: 'Cannot be empty')
  /// ```
  static Rule<Map<K, V>, E> notEmpty<K, V, E>({required E error}) =>
      PredicateRule(
        predicate: (value) => value.isNotEmpty,
        error: error,
      );

  /// Validates that the map has at least [min] entries.
  ///
  /// ```dart
  /// MapRules.minSize(1, error: 'At least one entry required')
  /// ```
  static Rule<Map<K, V>, E> minSize<K, V, E>(int min, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.length >= min,
        error: error,
      );

  /// Validates that the map has at most [max] entries.
  ///
  /// ```dart
  /// MapRules.maxSize(10, error: 'Maximum 10 entries')
  /// ```
  static Rule<Map<K, V>, E> maxSize<K, V, E>(int max, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.length <= max,
        error: error,
      );
}
