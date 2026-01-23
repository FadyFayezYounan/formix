import '../formix.dart';
import '../validation_result.dart';

/// Wraps a validator with lazy evaluation - skips validation if
/// the value hasn't changed since the last validation.
///
/// Useful for form fields where the same value is validated multiple
/// times (e.g., on every keystroke or rebuild).
///
/// ```dart
/// final lazyEmail = Lazy<String, String>(
///   validator: emailValidator,
/// );
///
/// lazyEmail.validate('test'); // Runs validation
/// lazyEmail.validate('test'); // Returns cached result (skipped)
/// lazyEmail.validate('test2'); // Runs validation (value changed)
/// ```
///
/// **Note**: Unlike most validators, [Lazy] has mutable internal state.
/// Create separate instances for each form field.
class Lazy<T, E> extends Formix<T, E> {
  /// Creates a lazy validator.
  ///
  /// [validator] is the underlying validator to wrap.
  /// [equals] optionally provides custom equality comparison.
  Lazy({
    required this.validator,
    this.equals,
  });

  /// The underlying validator.
  final Formix<T, E> validator;

  /// Custom equality function for comparing values.
  ///
  /// Defaults to `==` operator if not provided.
  final bool Function(T a, T b)? equals;

  T? _lastValue;
  ValidationResult<T, E>? _lastResult;
  bool _hasValidated = false;
  bool _isDirty = false;

  @override
  ValidationResult<T, E> validate(T value) {
    final eq = equals ?? _defaultEquals;

    // Return cached result if value unchanged and not dirty
    if (_hasValidated && !_isDirty && _lastValue != null) {
      if (eq(_lastValue as T, value)) {
        return _lastResult!;
      }
    }

    // Run validation
    _lastValue = value;
    _lastResult = validator.validate(value);
    _hasValidated = true;
    _isDirty = false;

    return _lastResult!;
  }

  /// Marks the validator as dirty, forcing re-validation on next call.
  ///
  /// Use this when external factors have changed that might affect
  /// validation results (e.g., dependent field values).
  void markDirty() {
    _isDirty = true;
  }

  /// Resets the validator to its initial state.
  ///
  /// Clears the cached value and result.
  void reset() {
    _lastValue = null;
    _lastResult = null;
    _hasValidated = false;
    _isDirty = false;
  }

  /// Returns the last validated value, or `null` if never validated.
  T? get lastValue => _lastValue;

  /// Returns the last validation result, or `null` if never validated.
  ValidationResult<T, E>? get lastResult => _lastResult;

  /// Returns `true` if validation has been run at least once.
  bool get hasValidated => _hasValidated;

  /// Returns `true` if marked dirty (will re-validate on next call).
  bool get isDirty => _isDirty;
}

bool _defaultEquals<T>(T a, T b) => a == b;
