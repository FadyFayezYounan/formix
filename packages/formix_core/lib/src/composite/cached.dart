import '../formix.dart';
import '../validation_result.dart';
import 'cache_strategy.dart';

/// Wraps a validator with caching to avoid redundant validations.
///
/// Useful for expensive validators or when the same values are
/// validated multiple times.
///
/// ```dart
/// final cachedEmail = Cached<String, String>(
///   validator: emailValidator,
///   strategy: LruCacheStrategy(maxSize: 100),
/// );
///
/// cachedEmail.validate('test@example.com'); // Runs validation
/// cachedEmail.validate('test@example.com'); // Returns cached result
/// ```
///
/// **Note**: Unlike most validators, [Cached] has mutable internal state
/// (the cache). Create separate instances if you need independent caches.
class Cached<T, E> extends Formix<T, E> {
  /// Creates a cached validator.
  ///
  /// [validator] is the underlying validator to cache results for.
  /// [strategy] defines the caching behavior (LRU, TTL, or Manual).
  /// [keyExtractor] optionally extracts a cache key from the value.
  Cached({
    required this.validator,
    required this.strategy,
    this.keyExtractor,
  });

  /// The underlying validator.
  final Formix<T, E> validator;

  /// The caching strategy to use.
  final CacheStrategy<T, E> strategy;

  /// Optional function to extract a cache key from the value.
  ///
  /// By default, the value itself is used as the key.
  /// Use this when you need custom equality for cache lookup.
  final T Function(T value)? keyExtractor;

  @override
  ValidationResult<T, E> validate(T value) {
    final key = keyExtractor?.call(value) ?? value;

    final cached = strategy.get(key);
    if (cached != null) {
      return cached;
    }

    final result = validator.validate(value);
    strategy.put(key, result);
    return result;
  }

  /// Invalidates the cached result for [value].
  ///
  /// The next validation of this value will run the underlying validator.
  void invalidate(T value) {
    final key = keyExtractor?.call(value) ?? value;
    strategy.invalidate(key);
  }

  /// Clears all cached results.
  void clearCache() {
    strategy.clear();
  }

  /// Returns the current number of cached entries.
  int get cacheSize => strategy.size;
}
