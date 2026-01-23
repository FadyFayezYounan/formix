import '../validation_result.dart';

/// Abstract cache strategy for validation results.
///
/// Implement this interface to create custom caching strategies
/// for use with [Cached] validators.
abstract class CacheStrategy<T, E> {
  /// Retrieves a cached result for [key], or `null` if not cached.
  ValidationResult<T, E>? get(T key);

  /// Stores [result] in the cache for [key].
  void put(T key, ValidationResult<T, E> result);

  /// Removes the cached result for [key].
  void invalidate(T key);

  /// Clears all cached results.
  void clear();

  /// Returns the current number of cached entries.
  int get size;
}

/// LRU (Least Recently Used) cache strategy with a maximum size.
///
/// When the cache exceeds [maxSize], the least recently accessed
/// entries are evicted.
///
/// ```dart
/// final strategy = LruCacheStrategy<String, String>(maxSize: 100);
/// ```
class LruCacheStrategy<T, E> implements CacheStrategy<T, E> {
  /// Creates an LRU cache strategy with [maxSize] maximum entries.
  LruCacheStrategy({this.maxSize = 100});

  /// Maximum number of entries to keep in cache.
  final int maxSize;

  final Map<T, ValidationResult<T, E>> _cache = {};
  final List<T> _accessOrder = [];

  @override
  ValidationResult<T, E>? get(T key) {
    final result = _cache[key];
    if (result != null) {
      // Move to end (most recently used)
      _accessOrder.remove(key);
      _accessOrder.add(key);
    }
    return result;
  }

  @override
  void put(T key, ValidationResult<T, E> result) {
    if (_cache.containsKey(key)) {
      _accessOrder.remove(key);
    } else if (_cache.length >= maxSize) {
      // Evict least recently used
      final lruKey = _accessOrder.removeAt(0);
      _cache.remove(lruKey);
    }

    _cache[key] = result;
    _accessOrder.add(key);
  }

  @override
  void invalidate(T key) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }

  @override
  void clear() {
    _cache.clear();
    _accessOrder.clear();
  }

  @override
  int get size => _cache.length;
}

/// TTL (Time To Live) cache strategy with expiration.
///
/// Cached entries expire after [ttl] duration and are automatically
/// removed on the next access.
///
/// ```dart
/// final strategy = TtlCacheStrategy<String, String>(
///   ttl: Duration(minutes: 5),
/// );
/// ```
class TtlCacheStrategy<T, E> implements CacheStrategy<T, E> {
  /// Creates a TTL cache strategy with [ttl] expiration duration.
  ///
  /// Optionally set [maxSize] to limit cache size (unlimited by default).
  TtlCacheStrategy({
    required this.ttl,
    this.maxSize,
  });

  /// Time to live for cached entries.
  final Duration ttl;

  /// Optional maximum cache size. If null, cache is unlimited.
  final int? maxSize;

  final Map<T, _TtlEntry<T, E>> _cache = {};

  @override
  ValidationResult<T, E>? get(T key) {
    final entry = _cache[key];
    if (entry == null) return null;

    if (DateTime.now().isAfter(entry.expiresAt)) {
      _cache.remove(key);
      return null;
    }

    return entry.result;
  }

  @override
  void put(T key, ValidationResult<T, E> result) {
    // Evict expired entries first
    _evictExpired();

    // Evict oldest if at max size
    if (maxSize != null && _cache.length >= maxSize! && !_cache.containsKey(key)) {
      _evictOldest();
    }

    _cache[key] = _TtlEntry(
      result: result,
      expiresAt: DateTime.now().add(ttl),
    );
  }

  @override
  void invalidate(T key) {
    _cache.remove(key);
  }

  @override
  void clear() {
    _cache.clear();
  }

  @override
  int get size => _cache.length;

  void _evictExpired() {
    final now = DateTime.now();
    _cache.removeWhere((_, entry) => now.isAfter(entry.expiresAt));
  }

  void _evictOldest() {
    if (_cache.isEmpty) return;

    T? oldestKey;
    DateTime? oldestTime;

    for (final entry in _cache.entries) {
      final createdAt = entry.value.expiresAt.subtract(ttl);
      if (oldestTime == null || createdAt.isBefore(oldestTime)) {
        oldestKey = entry.key;
        oldestTime = createdAt;
      }
    }

    if (oldestKey != null) {
      _cache.remove(oldestKey);
    }
  }
}

class _TtlEntry<T, E> {
  _TtlEntry({required this.result, required this.expiresAt});

  final ValidationResult<T, E> result;
  final DateTime expiresAt;
}

/// Manual cache strategy that never expires.
///
/// Entries remain in cache until explicitly invalidated or cleared.
/// Use this when you want full control over cache lifecycle.
///
/// ```dart
/// final strategy = ManualCacheStrategy<String, String>();
/// strategy.put('key', result);
/// // Later...
/// strategy.invalidate('key');
/// ```
class ManualCacheStrategy<T, E> implements CacheStrategy<T, E> {
  /// Creates a manual cache strategy.
  ///
  /// Optionally set [maxSize] to limit cache size (unlimited by default).
  ManualCacheStrategy({this.maxSize});

  /// Optional maximum cache size. If null, cache is unlimited.
  final int? maxSize;

  final Map<T, ValidationResult<T, E>> _cache = {};

  @override
  ValidationResult<T, E>? get(T key) => _cache[key];

  @override
  void put(T key, ValidationResult<T, E> result) {
    if (maxSize != null && _cache.length >= maxSize! && !_cache.containsKey(key)) {
      // Remove first entry (oldest)
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = result;
  }

  @override
  void invalidate(T key) {
    _cache.remove(key);
  }

  @override
  void clear() {
    _cache.clear();
  }

  @override
  int get size => _cache.length;
}
