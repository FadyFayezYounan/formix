/// Caching and lazy evaluation utilities for Formix validators.
///
/// This library provides performance optimizations:
///
/// - [CachedFormix] - Single-value memoization
/// - [LruCachedFormix] - Multi-value LRU cache
/// - [LazyFormix] - Deferred validator instantiation
/// - [ConditionalLazyFormix] - Conditional lazy instantiation
///
/// ## Quick Start
///
/// ```dart
/// // Cache single value (ideal for form fields)
/// final cached = emailValidator.cached();
///
/// // LRU cache for multiple values
/// final lruCached = searchValidator.lruCached(maxSize: 20);
///
/// // Lazy instantiation
/// final lazy = Validate.lazy(() => expensiveValidator());
/// ```
library;

export 'cached.dart';
export 'lru_cached.dart';
export 'lazy.dart';
