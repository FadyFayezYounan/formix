import '../formix.dart';
import '../validation_result.dart';

/// A validator wrapper that caches multiple validation results using LRU eviction.
///
/// Maintains a cache of the most recently validated values and their results.
/// When the cache reaches capacity, the least recently used entry is evicted.
///
/// ```dart
/// final validator = StringRules.email(error: 'Invalid').lruCached(maxSize: 10);
///
/// // Each unique value is cached
/// validator.validate('a@example.com'); // Computed, cached
/// validator.validate('b@example.com'); // Computed, cached
/// validator.validate('a@example.com'); // Cache hit!
/// ```
///
/// This is particularly useful for:
/// - Autocomplete/search fields with multiple recent values
/// - Dropdowns or select fields where users switch between options
/// - Any scenario where multiple distinct values are validated repeatedly
class LruCachedFormix<T, E> extends Formix<T, E> {
  /// Creates an LRU cached wrapper around [inner].
  ///
  /// [maxSize] determines the maximum number of cached results.
  /// Defaults to 10.
  LruCachedFormix(this._inner, {int maxSize = 10})
      : assert(maxSize > 0, 'maxSize must be positive'),
        _maxSize = maxSize;

  final Formix<T, E> _inner;
  final int _maxSize;
  final Map<T, ValidationResult<T, E>> _cache = {};
  final List<T> _accessOrder = [];

  /// The underlying validator being cached.
  Formix<T, E> get inner => _inner;

  /// The maximum number of cached results.
  int get maxSize => _maxSize;

  /// The current number of cached results.
  int get size => _cache.length;

  @override
  ValidationResult<T, E> validate(T value) {
    // Check for cache hit
    if (_cache.containsKey(value)) {
      // Move to end (most recently used)
      _accessOrder.remove(value);
      _accessOrder.add(value);
      return _cache[value]!;
    }

    // Compute result
    final result = _inner.validate(value);

    // Evict oldest if at capacity
    if (_cache.length >= _maxSize) {
      final oldest = _accessOrder.removeAt(0);
      _cache.remove(oldest);
    }

    // Cache the result
    _cache[value] = result;
    _accessOrder.add(value);

    return result;
  }

  /// Clears all cached results.
  ///
  /// ```dart
  /// final cached = emailRule.lruCached();
  /// cached.validate('a@example.com');
  /// cached.validate('b@example.com');
  /// cached.clear(); // Removes all cached results
  /// ```
  void clear() {
    _cache.clear();
    _accessOrder.clear();
  }

  /// Removes a specific value from the cache.
  ///
  /// Returns `true` if the value was in the cache.
  ///
  /// ```dart
  /// final cached = emailRule.lruCached();
  /// cached.validate('a@example.com');
  /// cached.remove('a@example.com'); // Returns true
  /// cached.remove('b@example.com'); // Returns false (not in cache)
  /// ```
  bool remove(T value) {
    if (_cache.containsKey(value)) {
      _cache.remove(value);
      _accessOrder.remove(value);
      return true;
    }
    return false;
  }

  /// Returns `true` if the value is in the cache.
  bool containsKey(T value) => _cache.containsKey(value);

  /// Returns the cached result for [value], or `null` if not cached.
  ///
  /// Does not update access order (use [validate] for that).
  ValidationResult<T, E>? peek(T value) => _cache[value];

  /// Returns all currently cached values in access order (oldest first).
  List<T> get cachedValues => List.unmodifiable(_accessOrder);
}
