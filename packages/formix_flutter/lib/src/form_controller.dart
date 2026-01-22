import 'package:flutter/foundation.dart';
import 'package:formix_core/formix_core.dart';
import 'field_controller.dart';

/// Result of form validation containing validity status and all field errors
class FormValidationResult<E> {
  /// Whether the entire form is valid
  final bool isValid;

  /// Map of field names to their validation errors
  final Map<String, List<E>> errors;

  /// Map of field names to their validated values
  final Map<String, dynamic> values;

  const FormValidationResult({
    required this.isValid,
    required this.errors,
    required this.values,
  });

  /// Create a valid result
  factory FormValidationResult.valid(Map<String, dynamic> values) {
    return FormValidationResult(
      isValid: true,
      errors: {},
      values: values,
    );
  }

  /// Create an invalid result
  factory FormValidationResult.invalid(
    Map<String, List<E>> errors,
    Map<String, dynamic> values,
  ) {
    return FormValidationResult(
      isValid: false,
      errors: errors,
      values: values,
    );
  }

  /// Get errors for a specific field
  List<E> errorsFor(String fieldName) => errors[fieldName] ?? [];

  /// Check if a specific field has errors
  bool hasErrorsFor(String fieldName) => errors.containsKey(fieldName);

  /// Get the first error for a field, if any
  E? firstErrorFor(String fieldName) {
    final fieldErrors = errorsFor(fieldName);
    return fieldErrors.isEmpty ? null : fieldErrors.first;
  }
}

/// Manages form-level state and validation for multiple fields
class FormixController<E> extends ChangeNotifier {
  final Map<String, FieldController<dynamic, E>> _fields = {};
  final List<FormRule<E>> _formRules = [];
  final Map<String, List<CrossFieldValidator<dynamic, E>>>
      _crossFieldValidators = {};
  FormValidationResult<E>? _lastValidationResult;

  /// All registered field controllers
  Map<String, FieldController<dynamic, E>> get fields =>
      Map.unmodifiable(_fields);

  /// Last validation result, if any
  FormValidationResult<E>? get lastValidationResult => _lastValidationResult;

  /// Whether the form is currently valid (based on last validation)
  bool get isValid => _lastValidationResult?.isValid ?? false;

  /// Whether any field has been touched
  bool get touched => _fields.values.any((field) => field.touched);

  /// Whether any field is dirty (modified from initial value)
  bool get dirty => _fields.values.any((field) => field.dirty);

  /// All current errors across all fields
  Map<String, List<E>> get errors {
    final result = <String, List<E>>{};
    for (final entry in _fields.entries) {
      final fieldErrors = entry.value.errors;
      if (fieldErrors.isNotEmpty) {
        result[entry.key] = fieldErrors;
      }
    }
    return result;
  }

  /// All current field values
  Map<String, dynamic> get values {
    return Map.fromEntries(
      _fields.entries.map((e) => MapEntry(e.key, e.value.value)),
    );
  }

  /// Register a field with its validator
  FieldController<T, E> registerField<T>({
    required String name,
    required Formix<T, E> validator,
    T? initialValue,
  }) {
    if (_fields.containsKey(name)) {
      throw StateError('Field "$name" is already registered');
    }

    final controller = FieldController<T, E>(
      name: name,
      validator: validator,
      initialValue: initialValue,
    );

    // Listen to field changes and notify form listeners
    controller.addListener(() {
      notifyListeners();
    });

    _fields[name] = controller;
    notifyListeners();

    return controller;
  }

  /// Unregister a field
  void unregisterField(String name) {
    final field = _fields.remove(name);
    field?.dispose();
    notifyListeners();
  }

  /// Get a field controller by name
  FieldController<T, E>? getField<T>(String name) {
    return _fields[name] as FieldController<T, E>?;
  }

  /// Validate all fields and return the result
  FormValidationResult<E> validateAll() {
    final allErrors = <String, List<E>>{};
    final allValues = <String, dynamic>{};

    // First, validate each field individually
    for (final entry in _fields.entries) {
      final fieldName = entry.key;
      final field = entry.value;

      // Validate the field
      final result = field.validate();
      allValues[fieldName] = field.value;

      // Collect errors
      if (result is Invalid<dynamic, E>) {
        allErrors[fieldName] = [result.error];
      }
    }

    // Then, validate cross-field validators
    for (final entry in _crossFieldValidators.entries) {
      final fieldName = entry.key;
      final validators = entry.value;
      final field = _fields[fieldName];

      if (field != null) {
        for (final validator in validators) {
          final result = validator.validateWithContext(
            field.value,
            allValues,
          );

          if (result is Invalid<dynamic, E>) {
            allErrors[fieldName] = [
              ...allErrors[fieldName] ?? [],
              result.error,
            ];
          }
        }
      }
    }

    // Finally, apply form-level rules
    for (final formRule in _formRules) {
      final ruleErrors = formRule.validate(allValues);
      if (ruleErrors != null) {
        for (final entry in ruleErrors.entries) {
          allErrors[entry.key] = [
            ...allErrors[entry.key] ?? [],
            entry.value,
          ];
        }
      }
    }

    final result = allErrors.isEmpty
        ? FormValidationResult<E>.valid(allValues)
        : FormValidationResult<E>.invalid(allErrors, allValues);

    _lastValidationResult = result;
    notifyListeners();

    return result;
  }

  /// Reset all fields to their initial values
  void reset() {
    for (final field in _fields.values) {
      field.reset();
    }
    _lastValidationResult = null;
    notifyListeners();
  }

  /// Mark all fields as touched
  void markAllTouched() {
    for (final field in _fields.values) {
      field.markTouched();
    }
    notifyListeners();
  }

  /// Add a form-level validation rule
  void addFormRule(FormRule<E> rule) {
    _formRules.add(rule);
    notifyListeners();
  }

  /// Add a cross-field validator for a specific field
  void addCrossFieldValidator<T>({
    required String fieldName,
    required CrossFieldValidator<T, E> validator,
  }) {
    _crossFieldValidators.putIfAbsent(fieldName, () => []);
    _crossFieldValidators[fieldName]!
        .add(validator as CrossFieldValidator<dynamic, E>);
    notifyListeners();
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    _fields.clear();
    super.dispose();
  }
}
