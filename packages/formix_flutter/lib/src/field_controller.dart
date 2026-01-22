import 'package:flutter/foundation.dart';
import 'package:formix_core/formix_core.dart';

/// Manages the state and validation of a single form field
class FieldController<T, E> extends ValueNotifier<T?> {
  /// The unique name/identifier for this field
  final String name;

  /// The validator for this field
  final Formix<T, E> validator;

  /// The initial value of the field
  final T? initialValue;

  /// The last validation result
  ValidationResult<T, E>? _lastResult;

  /// Whether the field has been touched (focused then blurred)
  bool _touched = false;

  /// Whether the field has been validated at least once
  bool _validated = false;

  FieldController({
    required this.name,
    required this.validator,
    this.initialValue,
  }) : super(initialValue);

  /// Current validation errors (empty if valid or not yet validated)
  List<E> get errors {
    final result = _lastResult;
    if (result == null) return [];
    return switch (result) {
      Valid() => [],
      Invalid(:final error) => [error],
      InvalidAll(:final errors) => errors,
    };
  }

  /// The first error, if any
  E? get firstError {
    final errs = errors;
    return errs.isEmpty ? null : errs.first;
  }

  /// Whether the field has errors
  bool get hasErrors => errors.isNotEmpty;

  /// Whether the field is currently valid (true if not yet validated)
  bool get isValid {
    final result = _lastResult;
    if (result == null) return true;
    return switch (result) {
      Valid() => true,
      Invalid() => false,
      InvalidAll() => false,
    };
  }

  /// Whether the field has been touched (focused then blurred)
  bool get touched => _touched;

  /// Whether the field value has changed from the initial value
  bool get dirty => value != initialValue;

  /// Whether the field has been validated at least once
  bool get validated => _validated;

  /// The last validation result
  ValidationResult<T, E>? get lastResult => _lastResult;

  /// Validate the current value
  ValidationResult<T, E> validate() {
    final currentValue = value;
    if (currentValue == null) {
      // For null values, we can't validate with a non-nullable validator
      // This should be handled at a higher level (e.g., required field check)
      // For now, we'll treat null as valid unless the validator itself handles it
      _lastResult = null;
      _validated = true;
      notifyListeners();
      return Valid(null as T); // This will only work if T is nullable
    }

    _lastResult = validator.validate(currentValue);
    _validated = true;
    notifyListeners();
    return _lastResult!;
  }

  /// Update the field value
  void updateValue(T? newValue) {
    value = newValue;
  }

  /// Mark the field as touched
  void markTouched() {
    if (!_touched) {
      _touched = true;
      notifyListeners();
    }
  }

  /// Mark the field as untouched
  void markUntouched() {
    if (_touched) {
      _touched = false;
      notifyListeners();
    }
  }

  /// Reset the field to its initial state
  void reset() {
    value = initialValue;
    _lastResult = null;
    _touched = false;
    _validated = false;
    notifyListeners();
  }

  /// Clear validation errors without resetting the value
  void clearErrors() {
    _lastResult = null;
    _validated = false;
    notifyListeners();
  }
}
