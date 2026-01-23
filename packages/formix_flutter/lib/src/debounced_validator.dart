import 'dart:async';

import 'package:formix_core/formix_core.dart';

import 'field_validator.dart';
import 'null_policy.dart';

/// A field validator that debounces validation to reduce computation
/// during rapid input (like typing).
///
/// Returns the cached result during the debounce period, then validates
/// after the delay.
///
/// ```dart
/// final debounced = emailValidator.toDebounced(
///   delay: Duration(milliseconds: 300),
/// );
///
/// // In StatefulWidget
/// TextFormField(
///   validator: debounced.validate,
/// )
///
/// // Don't forget to dispose
/// @override
/// void dispose() {
///   debounced.dispose();
///   super.dispose();
/// }
/// ```
class DebouncedFieldValidator {
  /// Creates a debounced field validator.
  ///
  /// [validator] - The underlying validator function.
  /// [delay] - The debounce delay. Defaults to 300ms.
  /// [validateImmediately] - If `true`, validates empty values immediately
  ///                         without debouncing. Defaults to `true`.
  DebouncedFieldValidator(
    this._validator, {
    Duration delay = const Duration(milliseconds: 300),
    this.validateImmediately = true,
  }) : _delay = delay;

  final String? Function(String?) _validator;
  final Duration _delay;

  /// Whether to validate empty values immediately without debouncing.
  final bool validateImmediately;

  Timer? _timer;
  String? _lastResult;
  String? _lastValue;
  bool _hasPendingValidation = false;

  /// Validates the input value with debouncing.
  ///
  /// Returns the cached result during debounce, then updates after delay.
  String? validate(String? value) {
    // Return cached if same value and no pending validation
    if (value == _lastValue && !_hasPendingValidation) {
      return _lastResult;
    }

    _timer?.cancel();
    _lastValue = value;

    // Validate immediately for empty values if configured
    if (validateImmediately && (value == null || value.isEmpty)) {
      _lastResult = _validator(value);
      _hasPendingValidation = false;
      return _lastResult;
    }

    // Debounce non-empty values
    _hasPendingValidation = true;
    _timer = Timer(_delay, () {
      _lastResult = _validator(value);
      _hasPendingValidation = false;
    });

    // Return previous result while debouncing
    return _lastResult;
  }

  /// Forces immediate validation without debouncing.
  ///
  /// Useful for form submission where you need the final result now.
  String? validateNow(String? value) {
    _timer?.cancel();
    _hasPendingValidation = false;
    _lastValue = value;
    _lastResult = _validator(value);
    return _lastResult;
  }

  /// Returns `true` if there is a pending debounced validation.
  bool get hasPendingValidation => _hasPendingValidation;

  /// Returns the last validated value.
  String? get lastValue => _lastValue;

  /// Returns the last validation result.
  String? get lastResult => _lastResult;

  /// Clears the cached result and cancels any pending validation.
  void clear() {
    _timer?.cancel();
    _lastResult = null;
    _lastValue = null;
    _hasPendingValidation = false;
  }

  /// Disposes resources. Always call this when done.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Extension to create debounced validators from [Formix] validators.
extension DebouncedValidatorExtension<E> on Formix<String, E> {
  /// Creates a debounced field validator from this validator.
  ///
  /// ```dart
  /// final debounced = emailValidator.toDebounced(
  ///   delay: Duration(milliseconds: 300),
  ///   formatter: (error) => error.message,
  /// );
  ///
  /// TextFormField(
  ///   validator: debounced.validate,
  /// )
  /// ```
  ///
  /// [delay] - The debounce delay. Defaults to 300ms.
  /// [formatter] - Converts error type [E] to display string.
  /// [nullPolicy] - How to handle null input values.
  /// [validateImmediately] - If `true`, validates empty values immediately.
  DebouncedFieldValidator toDebounced({
    Duration delay = const Duration(milliseconds: 300),
    String Function(E error)? formatter,
    NullPolicy<E>? nullPolicy,
    bool validateImmediately = true,
  }) {
    return DebouncedFieldValidator(
      toFieldValidator(formatter: formatter, nullPolicy: nullPolicy),
      delay: delay,
      validateImmediately: validateImmediately,
    );
  }
}

/// A cached field validator that memoizes the last validation result.
///
/// Unlike [DebouncedFieldValidator], this validates immediately but
/// caches the result for identical inputs.
///
/// ```dart
/// final cached = emailValidator.toCachedFieldValidator();
///
/// TextFormField(
///   validator: cached.validate,
/// )
/// ```
class CachedFieldValidator {
  /// Creates a cached field validator.
  CachedFieldValidator(this._validator);

  final String? Function(String?) _validator;
  String? _lastValue;
  String? _lastResult;
  bool _hasValidated = false;

  /// Validates the input value, returning cached result if unchanged.
  String? validate(String? value) {
    if (_hasValidated && value == _lastValue) {
      return _lastResult;
    }

    _lastValue = value;
    _lastResult = _validator(value);
    _hasValidated = true;
    return _lastResult;
  }

  /// Clears the cached result.
  void clear() {
    _lastValue = null;
    _lastResult = null;
    _hasValidated = false;
  }

  /// Returns `true` if there is a cached result.
  bool get hasCachedResult => _hasValidated;
}

/// Extension to create cached field validators from [Formix] validators.
extension CachedFieldValidatorExtension<E> on Formix<String, E> {
  /// Creates a cached field validator from this validator.
  ///
  /// ```dart
  /// final cached = emailValidator.toCachedFieldValidator();
  ///
  /// TextFormField(
  ///   validator: cached.validate,
  /// )
  /// ```
  CachedFieldValidator toCachedFieldValidator({
    String Function(E error)? formatter,
    NullPolicy<E>? nullPolicy,
  }) {
    return CachedFieldValidator(
      toFieldValidator(formatter: formatter, nullPolicy: nullPolicy),
    );
  }
}
