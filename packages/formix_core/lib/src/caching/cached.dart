import '../formix.dart';
import '../validation_result.dart';

/// A validator wrapper that caches the last validation result.
///
/// Returns the cached result if the input value hasn't changed,
/// avoiding redundant validation computations.
///
/// ```dart
/// final validator = StringRules.email(error: 'Invalid email').cached();
///
/// // First call computes the result
/// validator.validate('test@example.com'); // Computed
///
/// // Same value returns cached result instantly
/// validator.validate('test@example.com'); // Cached!
///
/// // Different value recomputes
/// validator.validate('other@example.com'); // Computed
/// ```
///
/// This is particularly useful for:
/// - Form fields that validate on every keystroke
/// - Expensive validation operations (regex, async-like patterns)
/// - Validators used multiple times with the same value
class CachedFormix<T, E> extends Formix<T, E> {
  /// Creates a cached wrapper around [inner].
  CachedFormix(this._inner);

  final Formix<T, E> _inner;
  T? _lastValue;
  ValidationResult<T, E>? _lastResult;
  bool _hasValidated = false;

  /// The underlying validator being cached.
  Formix<T, E> get inner => _inner;

  @override
  ValidationResult<T, E> validate(T value) {
    // Return cached result if input unchanged
    if (_hasValidated && _valuesEqual(_lastValue as T, value)) {
      return _lastResult!;
    }

    _lastValue = value;
    _lastResult = _inner.validate(value);
    _hasValidated = true;
    return _lastResult!;
  }

  /// Invalidates the cache, forcing recomputation on next validate call.
  ///
  /// ```dart
  /// final cached = emailRule.cached();
  /// cached.validate('test@example.com'); // Computed
  /// cached.validate('test@example.com'); // Cached
  /// cached.invalidate();
  /// cached.validate('test@example.com'); // Computed again
  /// ```
  void invalidate() {
    _hasValidated = false;
    _lastResult = null;
    _lastValue = null;
  }

  /// Returns `true` if there is a cached result available.
  bool get hasCachedResult => _hasValidated;

  /// Returns the last validated value, or `null` if no validation has occurred.
  T? get lastValue => _hasValidated ? _lastValue : null;

  /// Returns the cached result, or `null` if no validation has occurred.
  ValidationResult<T, E>? get cachedResult => _lastResult;

  bool _valuesEqual(T a, T b) {
    if (identical(a, b)) return true;
    if (a is List && b is List) return _listEquals(a, b);
    if (a is Map && b is Map) return _mapEquals(a, b);
    return a == b;
  }

  bool _listEquals<V>(List<V> a, List<V> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || a[key] != b[key]) return false;
    }
    return true;
  }
}
