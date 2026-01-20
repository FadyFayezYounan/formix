# Formix - Product Requirements Document (v3.0)
## Senior Flutter Developer Review & Roadmap

**Last Updated**: January 20, 2026  
**Status**: Active Development  
**Version**: 3.0 (Refactoring Phase)

---

## Table of Contents
1. [Executive Summary](#executive-summary)
2. [Current State Analysis](#current-state-analysis)
3. [Architecture Recommendations](#architecture-recommendations)
4. [Enhancements by Phase](#enhancements-by-phase)
5. [New Feature Packages](#new-feature-packages)
6. [Package Structure Changes](#package-structure-changes)
7. [Migration Guide](#migration-guide)

---

## Executive Summary

Formix is a well-architected, type-safe validation ecosystem for Dart with excellent composability. The current implementation demonstrates solid engineering principles (sealed classes, generics, composition patterns). This PRD outlines a strategic roadmap to enhance Formix into a world-class validation framework with broader ecosystem support, improved developer experience, and production-grade features.

**Vision**: Become the de facto validation solution for Dart/Flutter, comparable to industry leaders (Zod, Yup, Joi) but with Dart's type safety advantages.

---

## Current State Analysis

### Strengths ✅
- **Type-Safe Design**: Full generic support for T (input) and E (error) types
- **Composable Architecture**: Excellent separation of concerns (rules, composition, Flutter integration)
- **Extensible**: Easy to create custom validators
- **Fail-Fast & Collect Modes**: Flexibility in error handling strategies
- **Pure Dart Core**: No Flutter dependency at core level (reusable in backends, CLI, servers)
- **Sealed Classes**: Modern Dart features used effectively
- **Good Documentation**: Clear examples and API docs

### Current Limitations 🔴
1. **Limited Built-in Rules**: String and Number packages are basic, missing common patterns
   - No URL/URI validation
   - No phone number validation (international)
   - No password strength validation
   - No credit card validation
   - No date/datetime validation
   - No file/upload validation

2. **Flutter Integration Gaps**:
   - No multi-field validation support
   - No async validation (API checks, uniqueness)
   - No form state management helpers
   - No reactive form builders
   - No cross-field dependencies
   - No built-in form models/controllers

3. **Developer Experience Issues**:
   - No form state management pattern
   - No error message localization support
   - No schema/model generation from validators
   - No IDE support/code generation
   - No validation debugging tools

4. **Testing Challenges**:
   - Limited testing utilities
   - No snapshot testing support
   - No performance benchmarking tools
   - No test data generators

5. **Documentation Gaps**:
   - Limited advanced patterns documentation
   - No migration guides between versions
   - No common recipes/best practices guide
   - No troubleshooting guide

6. **Package Structure Issues**:
   - No clear separation for different use cases
   - Missing specialized packages (date, patterns, etc.)
   - No clear upgrade/compatibility strategy

---

## Architecture Recommendations

### 1. Core Package Restructuring

**Current Structure:**
```
formix_core/          (rules, composition, base abstractions)
formix_flutter/       (Flutter TextFormField integration)
formix_string/        (string rules)
formix_number/        (number rules)
```

**Recommended Structure:**
```
formix_core/          (rules, composition, base abstractions)
formix_flutter/       (Flutter TextFormField integration)
formix_rules/
  ├─ string/          (email, password, text patterns)
  ├─ number/          (int, double, currency validation)
  ├─ date/            (DateTime, date range validation)
  ├─ file/            (file size, type, path validation)
  └─ common/          (URL, UUID, phone, credit card, etc.)
formix_flutter_form/ (NEW - form state, validation controllers)
formix_async/        (NEW - async validators, debouncing)
formix_localization/ (NEW - i18n error messages)
formix_codegen/      (NEW - code generation, validators from models)
```

### 2. Recommended Improvements

#### A. Core Engine Enhancements
- [ ] Add `Validator` typedef for cleaner code: `typedef Validator<T, E> = Formix<T, E>;`
- [ ] Add result builders for common patterns
- [ ] Add `fromJson`/`toJson` support for ValidationResult
- [ ] Performance optimizations for large validator chains
- [ ] Memory profiling support

#### B. Error Handling
- [ ] Rich error context (location, value, metadata)
- [ ] Structured error types (base class or sealed class pattern)
- [ ] Error aggregation with context preservation
- [ ] Stack trace support for debugging

#### C. Type Safety Improvements
- [ ] Runtime type information preservation
- [ ] Type-safe error builders
- [ ] Better inference for generic types
- [ ] Sealed error class recommendations

---

## Enhancements by Phase

## Phase 1: Foundation (High Priority)
### Timeline: Weeks 1-4 | Impact: Core stability & developer experience

#### 1.1 Enhanced String Rules Package
**File**: `packages/formix_string/lib/src/string_rules.dart`

**New Rules to Add:**
```dart
// URL & URI validation
static Rule<String, E> url<E>({required E error})
static Rule<String, E> uri<E>({required E error})

// Phone number validation
static Rule<String, E> phone<E>({
  required E error,
  String? countryCode = 'US',
  bool strict = true,
})

// Slug validation
static Rule<String, E> slug<E>({required E error})

// Hex color validation
static Rule<String, E> hexColor<E>({required E error})

// UUID validation
static Rule<String, E> uuid<E>({
  required E error,
  UuidVersion version = UuidVersion.v4,
})

// Credit card validation (Luhn algorithm)
static Rule<String, E> creditCard<E>({required E error})

// IBAN validation
static Rule<String, E> iban<E>({required E error})

// IP address validation
static Rule<String, E> ipAddress<E>({
  required E error,
  IpVersion version = IpVersion.both,
})

// Semver validation
static Rule<String, E> semver<E>({required E error})

// Password strength validation
static Rule<String, E> passwordStrength<E>({
  required E error,
  int minLength = 8,
  bool requireUppercase = true,
  bool requireLowercase = true,
  bool requireDigits = true,
  bool requireSpecialChars = true,
})

// Base64 validation
static Rule<String, E> base64<E>({required E error})

// JSON validation
static Rule<String, E> jsonFormat<E>({required E error})

// JWT validation
static Rule<String, E> jwt<E>({required E error})
```

**Implementation Approach:**
- Use industry-standard regex patterns
- Add comprehensive unit tests
- Document with examples
- Add performance benchmarks for complex patterns

#### 1.2 Enhanced Number Rules Package
**File**: `packages/formix_number/lib/src/number_rules.dart`

**New Rules to Add:**
```dart
// Integer-specific
static Rule<int, E> even<E>({required E error})
static Rule<int, E> odd<E>({required E error})
static Rule<int, E> prime<E>({required E error})
static Rule<int, E> divisibleBy<E>(int divisor, {required E error})

// Double/Decimal-specific
static Rule<double, E> finite<E>({required E error})
static Rule<double, E> maxDecimalPlaces<E>(int max, {required E error})
static Rule<double, E> minDecimalPlaces<E>(int min, {required E error})
static Rule<double, E> percentage<E>({required E error})

// Num generic
static Rule<T, E> multipleOf<T extends num, E>(T base, {required E error})
static Rule<T, E> between<T extends num, E>(T min, T max, {required E error})
static Rule<T, E> notBetween<T extends num, E>(T min, T max, {required E error})

// Currency validation
static Rule<double, E> currency<E>({
  required E error,
  int decimalPlaces = 2,
  String? currencyCode,
})
```

#### 1.3 New Date/DateTime Rules Package
**New Package**: `packages/formix_date/`

```dart
pubspec.yaml:
name: formix_date
description: Date and time validation rules for Formix

lib/src/date_rules.dart:

abstract final class DateRules {
  // Basic validations
  static Rule<DateTime, E> isDate<E>({required E error})
  static Rule<DateTime, E> isFuture<E>({required E error})
  static Rule<DateTime, E> isPast<E>({required E error})
  static Rule<DateTime, E> isToday<E>({required E error})
  
  // Range validations
  static Rule<DateTime, E> after<E>(DateTime date, {required E error})
  static Rule<DateTime, E> before<E>(DateTime date, {required E error})
  static Rule<DateTime, E> between<E>(DateTime start, DateTime end, {required E error})
  static Rule<DateTime, E> withinDays<E>(int days, {required E error})
  static Rule<DateTime, E> withinMonths<E>(int months, {required E error})
  static Rule<DateTime, E> withinYears<E>(int years, {required E error})
  
  // Age validations
  static Rule<DateTime, E> minAge<E>(int years, {required E error})
  static Rule<DateTime, E> maxAge<E>(int years, {required E error})
  static Rule<DateTime, E> ageRange<E>(int minYears, int maxYears, {required E error})
  
  // Format validations (for string parsing)
  static Rule<String, E> dateFormat<E>(
    String format, {
    required E error,
    String? locale,
  })
  
  // Comparative
  static Rule<DateTime, E> isWeekday<E>({required E error})
  static Rule<DateTime, E> isWeekend<E>({required E error})
  static Rule<DateTime, E> isBusinessDay<E>({required E error})
}
```

#### 1.4 Add Async Validation Support
**New File**: `packages/formix_core/lib/src/async_formix.dart`

```dart
abstract class AsyncFormix<T, E> {
  const AsyncFormix();
  
  Future<ValidationResult<T, E>> validateAsync(T value);
  
  // Composition methods
  AsyncFormix<T, E> andThenAsync(AsyncFormix<T, E> next);
  AsyncFormix<T, E> andThenSync(Formix<T, E> next);
  AsyncFormix<T, E> debounce(Duration duration);
  AsyncFormix<T, E> timeout(Duration duration, {required E onTimeout});
  AsyncFormix<T, E> cache({Duration ttl = const Duration(minutes: 5)});
  AsyncFormix<T, E> retry({
    int maxAttempts = 3,
    Duration delay = const Duration(milliseconds: 100),
    bool exponentialBackoff = true,
  });
}

// Concrete implementations
class AsyncRule<T, E> extends AsyncFormix<T, E> {
  const AsyncRule({required this.validator});
  final Future<ValidationResult<T, E>> Function(T value) validator;
  
  @override
  Future<ValidationResult<T, E>> validateAsync(T value) => validator(value);
}

class AsyncAll<T, E> extends AsyncFormix<T, E> {
  const AsyncAll(this.validators);
  final List<AsyncFormix<T, E>> validators;
  
  @override
  Future<ValidationResult<T, E>> validateAsync(T value) async {
    for (final validator in validators) {
      final result = await validator.validateAsync(value);
      if (result.isInvalid) return result;
    }
    return Valid(value);
  }
}

class AsyncAny<T, E> extends AsyncFormix<T, E> {
  const AsyncAny(this.validators, {this.fallbackError});
  final List<AsyncFormix<T, E>> validators;
  final E? fallbackError;
  
  @override
  Future<ValidationResult<T, E>> validateAsync(T value) async {
    for (final validator in validators) {
      final result = await validator.validateAsync(value);
      if (result.isValid) return result;
    }
    return Invalid(fallbackError as E);
  }
}

// Common async patterns
class UniqueAsync<T, E> extends AsyncFormix<T, E> {
  const UniqueAsync({
    required this.checker,
    required this.error,
  });
  
  final Future<bool> Function(T value) checker;
  final E error;
  
  @override
  Future<ValidationResult<T, E>> validateAsync(T value) async {
    final isUnique = await checker(value);
    return isUnique ? Valid(value) : Invalid(error);
  }
}
```

**Usage Example:**
```dart
// API validator
final emailUnique = UniqueAsync<String, String>(
  checker: (email) async {
    final response = await http.post('/api/check-email', body: {'email': email});
    return response.statusCode == 200;
  },
  error: 'Email already registered',
);

// Debounced async validation
final debouncedValidator = emailUnique.debounce(Duration(milliseconds: 500));

// Retry with exponential backoff
final reliableValidator = emailUnique.retry(
  maxAttempts: 3,
  exponentialBackoff: true,
);
```

#### 1.5 Testing Utilities Package
**New Package**: `packages/formix_testing/`

```dart
// lib/src/testing_utils.dart

/// Test helpers and matchers
class ValidationTestHelpers {
  // Matchers
  static Matcher isValid({T? value})
  static Matcher isInvalid({E? error})
  static Matcher isInvalidAll({List<E>? errors})
  static Matcher hasError(E error)
  static Matcher hasErrors(List<E> errors)
  
  // Builders
  static Formix<T, E> mockValidator({
    required ValidationResult<T, E> Function(T) onValidate,
  })
  
  // Test data generators
  static List<String> validEmails()
  static List<String> invalidEmails()
  static List<String> validPasswords()
  static List<String> weakPasswords()
  static List<int> validAges()
  static List<int> invalidAges()
  
  // Performance testing
  static Future<Duration> benchmarkValidator<T, E>(
    Formix<T, E> validator,
    T testValue, {
    int iterations = 1000,
  })
  
  static void expectPerformance<T, E>(
    Formix<T, E> validator,
    T testValue, {
    Duration maxTime = const Duration(milliseconds: 100),
  })
}

// lib/src/test_matchers.dart
class FormixMatchers {
  static Matcher validResult<T, E>([T? expectedValue])
  static Matcher invalidResult<T, E>([E? expectedError])
  static Matcher invalidAllResult<T, E>([List<E>? expectedErrors])
}
```

#### 1.6 Localization Support
**New Package**: `packages/formix_localization/`

```dart
// lib/src/error_formatter.dart
abstract class ErrorFormatter<E> {
  String format(E error, {Locale? locale});
  Map<String, String> getMessages({Locale? locale});
}

// Built-in formatters
class DefaultErrorFormatter implements ErrorFormatter<String> {
  const DefaultErrorFormatter();
  
  @override
  String format(String error, {Locale? locale}) => error;
  
  @override
  Map<String, String> getMessages({Locale? locale}) => {};
}

class LocalizedErrorFormatter implements ErrorFormatter<String> {
  LocalizedErrorFormatter(this.messages);
  
  final Map<Locale, Map<String, String>> messages;
  
  @override
  String format(String error, {Locale? locale}) {
    final loc = locale ?? Locale('en');
    return messages[loc]?[error] ?? error;
  }
  
  @override
  Map<String, String> getMessages({Locale? locale}) {
    return messages[locale ?? Locale('en')] ?? {};
  }
}

// Usage in Flutter
extension FormixLocalizationExtension<E> on Formix<String, E> {
  String? Function(String?) toLocalizedFieldValidator({
    required ErrorFormatter<E> formatter,
    Locale? locale,
    NullPolicy<E>? nullPolicy,
  }) {
    return (String? input) {
      final result = validate(input ?? '');
      return switch (result) {
        Valid() => null,
        Invalid(:final error) => formatter.format(error, locale: locale),
        InvalidAll(:final errors) => errors.isNotEmpty 
          ? formatter.format(errors.first, locale: locale)
          : null,
      };
    };
  }
}
```

---

## Phase 2: Flutter Integration (High Priority)
### Timeline: Weeks 5-8 | Impact: Developer experience & form management

#### 2.1 Form State Management Package
**New Package**: `packages/formix_flutter_form/`

```dart
// lib/src/form_state.dart
enum FieldState {
  initial,
  focused,
  blurred,
  validating,
  valid,
  invalid,
  submitted,
}

class FieldValidationState<T, E> {
  final T? value;
  final ValidationResult<T, E>? result;
  final FieldState state;
  final bool isDirty;
  final bool isTouched;
  final bool isValidating;

  const FieldValidationState({
    this.value,
    this.result,
    this.state = FieldState.initial,
    this.isDirty = false,
    this.isTouched = false,
    this.isValidating = false,
  });

  bool get isValid => result?.isValid ?? false;
  bool get isInvalid => result?.isInvalid ?? false;
  bool get isPristine => !isDirty;
  bool get canShowError => isTouched && isInvalid;
  bool get canShowHelp => !isInvalid && isTouched;

  FieldValidationState<T, E> copyWith({
    T? value,
    ValidationResult<T, E>? result,
    FieldState? state,
    bool? isDirty,
    bool? isTouched,
    bool? isValidating,
  }) {
    return FieldValidationState(
      value: value ?? this.value,
      result: result ?? this.result,
      state: state ?? this.state,
      isDirty: isDirty ?? this.isDirty,
      isTouched: isTouched ?? this.isTouched,
      isValidating: isValidating ?? this.isValidating,
    );
  }
}

// lib/src/form_controller.dart
class FormController<T extends Object> extends ChangeNotifier {
  final Map<String, Formix<dynamic, dynamic>> _validators = {};
  final Map<String, FieldValidationState> _fieldStates = {};
  final Map<String, dynamic> _values = {};

  /// Register a field with its validator
  void registerField<V, E>(
    String fieldName,
    Formix<V, E> validator, [
    V? initialValue,
  ]) {
    _validators[fieldName] = validator;
    _fieldStates[fieldName] = FieldValidationState<V, E>(value: initialValue);
    if (initialValue != null) {
      _values[fieldName] = initialValue;
    }
  }

  /// Get field state
  FieldValidationState getFieldState(String fieldName) {
    return _fieldStates[fieldName] ?? FieldValidationState();
  }

  /// Get field value
  V? getFieldValue<V>(String fieldName) {
    return _values[fieldName] as V?;
  }

  /// Set field value and validate
  void setFieldValue<V, E>(String fieldName, V value) {
    final validator = _validators[fieldName] as Formix<V, E>?;
    if (validator == null) return;

    _values[fieldName] = value;
    final result = validator.validate(value);
    _fieldStates[fieldName] = getFieldState(fieldName).copyWith(
      value: value,
      result: result,
      isDirty: true,
      state: result.isValid ? FieldState.valid : FieldState.invalid,
    );

    notifyListeners();
  }

  /// Mark field as touched
  void touchField(String fieldName) {
    final state = getFieldState(fieldName);
    _fieldStates[fieldName] = state.copyWith(isTouched: true);
    notifyListeners();
  }

  /// Focus field
  void focusField(String fieldName) {
    final state = getFieldState(fieldName);
    _fieldStates[fieldName] = state.copyWith(state: FieldState.focused);
    notifyListeners();
  }

  /// Blur field
  void blurField(String fieldName) {
    final state = getFieldState(fieldName);
    _fieldStates[fieldName] = state.copyWith(
      state: state.isInvalid ? FieldState.invalid : FieldState.blurred,
      isTouched: true,
    );
    notifyListeners();
  }

  /// Validate single field
  bool validateField(String fieldName) {
    final value = _values[fieldName];
    if (value == null) return false;

    final validator = _validators[fieldName];
    if (validator == null) return false;

    final result = (validator as Formix<dynamic, dynamic>).validate(value);
    _fieldStates[fieldName] = getFieldState(fieldName).copyWith(
      result: result,
      state: result.isValid ? FieldState.valid : FieldState.invalid,
    );

    notifyListeners();
    return result.isValid;
  }

  /// Validate entire form
  Future<bool> validateForm() async {
    bool allValid = true;
    for (final fieldName in _validators.keys) {
      if (!validateField(fieldName)) {
        allValid = false;
      }
    }
    return allValid;
  }

  /// Reset form
  void resetForm() {
    _fieldStates.forEach((key, state) {
      _fieldStates[key] = state.copyWith(
        value: null,
        result: null,
        isDirty: false,
        isTouched: false,
        state: FieldState.initial,
      );
    });
    _values.clear();
    notifyListeners();
  }

  /// Get all form data
  Map<String, dynamic> getFormData() => Map.from(_values);

  /// Check if entire form is valid
  bool get isFormValid => _fieldStates.values.every((state) => state.isValid);
  
  /// Check if entire form is dirty
  bool get isFormDirty => _fieldStates.values.any((state) => state.isDirty);
  
  /// Check if any field is validating
  bool get isValidating => _fieldStates.values.any((state) => state.isValidating);
}

// lib/src/form_widgets.dart
class FormixTextField extends StatefulWidget {
  const FormixTextField({
    Key? key,
    required this.controller,
    required this.fieldName,
    required this.validator,
    this.formatter,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorBuilder,
    this.inputDecoration,
  }) : super(key: key);

  final FormController controller;
  final String fieldName;
  final Formix<String, dynamic> validator;
  final String Function(dynamic)? formatter;
  final String? labelText;
  final String? hintText;
  final String? helperText;
  final Widget Function(BuildContext, dynamic)? errorBuilder;
  final InputDecoration? inputDecoration;

  @override
  State<FormixTextField> createState() => _FormixTextFieldState();
}

class _FormixTextFieldState extends State<FormixTextField> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    widget.controller.addListener(_onControllerChange);
  }

  void _onControllerChange() {
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldState = widget.controller.getFieldState(widget.fieldName);
    final error = fieldState.isInvalid ? fieldState.result?.errorOrNull : null;

    return TextFormField(
      controller: _textController,
      onChanged: (value) => widget.controller.setFieldValue(widget.fieldName, value),
      onFocus: () => widget.controller.focusField(widget.fieldName),
      onBlur: () => widget.controller.blurField(widget.fieldName),
      decoration: (widget.inputDecoration ?? InputDecoration()).copyWith(
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: fieldState.canShowHelp ? widget.helperText : null,
        errorText: fieldState.canShowError && error != null
            ? widget.formatter?.call(error) ?? error.toString()
            : null,
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: fieldState.isInvalid && fieldState.isTouched
                ? Colors.red
                : Colors.grey,
          ),
        ),
      ),
    );
  }
}
```

#### 2.2 Form Builder Widget
**File**: `packages/formix_flutter_form/lib/src/form_builder.dart`

```dart
class FormBuilder extends StatefulWidget {
  const FormBuilder({
    Key? key,
    required this.builder,
    required this.validators,
    this.onSubmit,
    this.onChanged,
  }) : super(key: key);

  final Widget Function(BuildContext, FormController, bool isSubmitting) builder;
  final Map<String, Formix<dynamic, dynamic>> validators;
  final Future<void> Function(Map<String, dynamic>)? onSubmit;
  final void Function(Map<String, dynamic>)? onChanged;

  @override
  State<FormBuilder> createState() => _FormBuilderState();
}

class _FormBuilderState extends State<FormBuilder> {
  late FormController _controller;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller = FormController();
    widget.validators.forEach((fieldName, validator) {
      _controller.registerField(fieldName, validator);
    });
    _controller.addListener(() {
      widget.onChanged?.call(_controller.getFormData());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!(await _controller.validateForm())) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit?.call(_controller.getFormData());
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        return widget.builder(context, _controller, _isSubmitting);
      },
    );
  }
}
```

#### 2.3 Cross-Field Validation
**File**: `packages/formix_core/lib/src/composite/cross_field.dart`

```dart
class CrossFieldValidator<T extends Object, E> extends Formix<T, E> {
  const CrossFieldValidator({
    required this.validator,
    required this.dependencies,
  });

  final ValidationResult<T, E> Function(T value, Map<String, dynamic> context) validator;
  final Set<String> dependencies;

  @override
  ValidationResult<T, E> validate(T value) {
    // This requires context to be passed separately
    throw UnimplementedError(
      'Use validateWithContext to provide cross-field dependencies',
    );
  }

  ValidationResult<T, E> validateWithContext(
    T value,
    Map<String, dynamic> context,
  ) {
    return validator(value, context);
  }
}

// Extension for easy use
extension CrossFieldValidation<T extends Object, E> on FormController {
  bool validateCrossField<V extends Object>(
    String fieldName,
    CrossFieldValidator<V, E> validator,
  ) {
    final value = getFieldValue<V>(fieldName);
    if (value == null) return false;

    final context = getFormData();
    final result = validator.validateWithContext(value, context);
    
    final state = getFieldState(fieldName);
    _fieldStates[fieldName] = state.copyWith(
      result: result,
      state: result.isValid ? FieldState.valid : FieldState.invalid,
    );

    notifyListeners();
    return result.isValid;
  }
}
```

#### 2.4 Reactive Form Support
**File**: `packages/formix_flutter_form/lib/src/reactive_form.dart`

```dart
/// ValueNotifier-based reactive form support
class ReactiveFormModel<T extends Object> {
  final Map<String, ValueNotifier<FieldValidationState>> _fields = {};
  final Map<String, dynamic> _validators = {};

  void registerField<V, E>(
    String fieldName,
    Formix<V, E> validator,
  ) {
    _validators[fieldName] = validator;
    _fields[fieldName] = ValueNotifier(FieldValidationState<V, E>());
  }

  ValueNotifier<FieldValidationState<V, E>> getFieldNotifier<V, E>(String fieldName) {
    return _fields[fieldName] as ValueNotifier<FieldValidationState<V, E>>;
  }

  void setFieldValue<V, E>(String fieldName, V value) {
    final validator = _validators[fieldName] as Formix<V, E>;
    final result = validator.validate(value);
    final state = getFieldNotifier<V, E>(fieldName).value;

    getFieldNotifier<V, E>(fieldName).value = state.copyWith(
      value: value,
      result: result,
      isDirty: true,
      state: result.isValid ? FieldState.valid : FieldState.invalid,
    );
  }

  void dispose() {
    for (final notifier in _fields.values) {
      notifier.dispose();
    }
  }
}

// Usage
class ReactiveFormixTextField extends StatefulWidget {
  const ReactiveFormixTextField({
    Key? key,
    required this.model,
    required this.fieldName,
  }) : super(key: key);

  final ReactiveFormModel model;
  final String fieldName;

  @override
  State<ReactiveFormixTextField> createState() => _ReactiveFormixTextFieldState();
}
```

---

## Phase 3: Advanced Features (Medium Priority)
### Timeline: Weeks 9-12 | Impact: Production-grade features

#### 3.1 Code Generation Support
**New Package**: `packages/formix_codegen/`

Allows generating validators from Dart models using annotations:

```dart
// Example usage
@ValidatedModel()
class LoginRequest {
  @StringRule(
    required: true,
    minLength: 3,
    maxLength: 100,
    email: true,
  )
  final String email;

  @StringRule(
    required: true,
    minLength: 8,
    passwordStrength: PasswordStrength.strong,
  )
  final String password;

  LoginRequest({required this.email, required this.password});
}

// Generated code (generated by build_runner)
// lib/src/models/login_request.g.dart
extension LoginRequestValidators on LoginRequest {
  static Formix<LoginRequest, LoginRequestError> get validator =>
      _LoginRequestValidator();

  static Formix<String, EmailError> get emailValidator =>
      _EmailValidator();

  static Formix<String, PasswordError> get passwordValidator =>
      _PasswordValidator();
}

sealed class LoginRequestError {
  const LoginRequestError();
}

class EmailValidationError extends LoginRequestError {
  final EmailError error;
  const EmailValidationError(this.error);
}

class PasswordValidationError extends LoginRequestError {
  final PasswordError error;
  const PasswordValidationError(this.error);
}

// Internal validators
class _LoginRequestValidator extends Formix<LoginRequest, LoginRequestError> {
  @override
  ValidationResult<LoginRequest, LoginRequestError> validate(LoginRequest value) {
    final emailResult = _EmailValidator().validate(value.email);
    if (emailResult.isInvalid) {
      return Invalid(EmailValidationError(emailResult.errorOrNull as EmailError));
    }

    final passwordResult = _PasswordValidator().validate(value.password);
    if (passwordResult.isInvalid) {
      return Invalid(PasswordValidationError(passwordResult.errorOrNull as PasswordError));
    }

    return Valid(value);
  }
}
```

**Build Configuration**: `build.yaml`
```yaml
targets:
  $default:
    builders:
      formix_codegen:
        enabled: true
        options:
          generate_equality: true
          generate_copyWith: false
```

#### 3.2 API Validation Rules Package
**New Package**: `packages/formix_api/`

Pre-built async validators for common API patterns:

```dart
abstract final class ApiRules {
  /// Check if email exists (async)
  static AsyncRule<String, E> emailExists<E>({
    required Future<bool> Function(String) checker,
    required E error,
  })

  /// Check if username is available (async)
  static AsyncRule<String, E> usernameAvailable<E>({
    required Future<bool> Function(String) checker,
    required E error,
    Duration debounce = const Duration(milliseconds: 500),
  })

  /// Generic async uniqueness check
  static AsyncRule<T, E> unique<T, E>({
    required Future<bool> Function(T) checker,
    required E error,
    Duration debounce = const Duration(milliseconds: 500),
  })

  /// Rate limiting for API calls
  static AsyncRule<T, E> rateLimit<T, E>({
    required AsyncFormix<T, E> validator,
    required Duration window,
    required int maxAttempts,
  })
}
```

#### 3.3 Performance & Optimization Features
**File**: `packages/formix_core/lib/src/performance.dart`

```dart
/// Caches validation results
class CachedValidator<T, E> extends Formix<T, E> {
  CachedValidator(
    this.validator, {
    this.ttl = const Duration(minutes: 5),
    this.maxSize = 100,
  });

  final Formix<T, E> validator;
  final Duration ttl;
  final int maxSize;
  final Map<T, CacheEntry<E>> _cache = {};

  @override
  ValidationResult<T, E> validate(T value) {
    final cached = _cache[value];
    if (cached != null && !cached.isExpired) {
      return cached.result;
    }

    final result = validator.validate(value);
    if (_cache.length >= maxSize) {
      // Remove oldest entry
      _cache.remove(_cache.keys.first);
    }
    _cache[value] = CacheEntry(result, DateTime.now().add(ttl));

    return result;
  }

  void clearCache() => _cache.clear();
}

class CacheEntry<E> {
  final ValidationResult<dynamic, E> result;
  final DateTime expiresAt;

  CacheEntry(this.result, this.expiresAt);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Profiles validator performance
class ProfilingValidator<T, E> extends Formix<T, E> {
  ProfilingValidator(this.validator, {this.name = 'Validator'});

  final Formix<T, E> validator;
  final String name;
  final List<Duration> _durations = [];

  @override
  ValidationResult<T, E> validate(T value) {
    final stopwatch = Stopwatch()..start();
    final result = validator.validate(value);
    stopwatch.stop();

    _durations.add(stopwatch.elapsed);
    return result;
  }

  Map<String, dynamic> getStats() {
    if (_durations.isEmpty) return {};

    final sorted = _durations.toList()..sort();
    final avg = _durations.reduce((a, b) => a + b) ~/ _durations.length;

    return {
      'name': name,
      'count': _durations.length,
      'min': _durations.reduce((a, b) => a < b ? a : b),
      'max': _durations.reduce((a, b) => a > b ? a : b),
      'avg': avg,
      'median': sorted[sorted.length ~/ 2],
      'p95': sorted[(sorted.length * 0.95).toInt()],
      'p99': sorted[(sorted.length * 0.99).toInt()],
    };
  }

  void resetStats() => _durations.clear();
}
```

#### 3.4 Validation Debugging Tools
**New Package**: `packages/formix_debug/`

```dart
/// Debug validator that logs all validations
class DebugValidator<T, E> extends Formix<T, E> {
  DebugValidator(
    this.validator, {
    this.name = 'Validator',
    this.logger,
  });

  final Formix<T, E> validator;
  final String name;
  final void Function(String)? logger;

  @override
  ValidationResult<T, E> validate(T value) {
    final log = _log;
    log('[$name] Validating: $value');

    final result = validator.validate(value);

    if (result.isValid) {
      log('[$name] ✓ Valid');
    } else {
      log('[$name] ✗ Invalid: ${result.errorOrNull}');
      if (result.errors.length > 1) {
        result.errors.forEach((e) => log('  - $e'));
      }
    }

    return result;
  }

  void _log(String message) {
    if (logger != null) {
      logger!(message);
    } else {
      debugPrint(message);
    }
  }
}

/// Validation tree visualizer
class ValidatorTreeVisualizer<T, E> {
  final Formix<T, E> validator;

  const ValidatorTreeVisualizer(this.validator);

  String visualize({int depth = 0}) {
    // Implementation that recursively visualizes validator structure
    return _buildTree(validator, depth);
  }

  String _buildTree(Formix<T, E> validator, int depth) {
    // Recursive tree building
    final indent = '  ' * depth;
    final type = validator.runtimeType;
    
    // Use reflection or pattern matching to show structure
    return '$indent- $type';
  }
}
```

---

## Phase 4: Ecosystem & Documentation (Medium Priority)
### Timeline: Weeks 13-16 | Impact: Community adoption & growth

#### 4.1 Comprehensive Documentation
- **API Reference**: Auto-generated from dartdoc
- **Getting Started Guide**: Step-by-step tutorials
- **Recipe Book**: Common patterns and solutions
- **Performance Guide**: Best practices and optimization
- **Migration Guides**: Version upgrade paths
- **Architecture Guide**: Deep dive into design decisions
- **Video Tutorials**: Interactive learning content

#### 4.2 Example Applications
- **Basic Form**: Simple contact form
- **Registration Flow**: Multi-step form with async validation
- **Dynamic Forms**: Conditional fields and cross-field validation
- **Advanced Form**: Real-world e-commerce checkout form
- **Reactive Forms**: Using ValueNotifier/Provider patterns
- **Server-Side Validation**: Pure Dart backend validator
- **Internationalized Forms**: Multi-language error messages

#### 4.3 Community & Support
- **GitHub Discussions**: Q&A and feature discussions
- **Discord Community**: Real-time support and networking
- **Contributing Guide**: Clear contribution pathway
- **Issue Templates**: Standardized bug reports and feature requests
- **Code of Conduct**: Community guidelines

#### 4.4 Performance Benchmarking Suite
**New Package**: `packages/formix_benchmarks/`

```dart
void main() {
  final validators = {
    'simple_email': StringRules.email(error: 'Invalid'),
    'complex_password': Validate.all<String, String>([
      StringRules.minLength(8, error: 'Too short'),
      StringRules.hasUppercase(error: 'Needs uppercase'),
      StringRules.hasDigit(error: 'Needs digit'),
      StringRules.hasSpecialChar(error: 'Needs special'),
    ]),
    'composite': Validate.chain<String, String>([
      StringRules.required(error: 'Required'),
      StringRules.minLength(3, error: 'Too short'),
      StringRules.email(error: 'Invalid'),
    ]),
  };

  for (final entry in validators.entries) {
    final prof = ProfilingValidator(entry.value, name: entry.key);
    
    for (int i = 0; i < 10000; i++) {
      prof.validate('test@example.com');
    }

    final stats = prof.getStats();
    print('${entry.key}: ${stats['avg']}ms (p95: ${stats['p95']}ms)');
  }
}
```

---

## Phase 5: Advanced Integrations (Lower Priority)
### Timeline: Future Quarters | Impact: Extended ecosystem

#### 5.1 Provider Integration Package
```dart
// formix_provider
class FormController<T> with ChangeNotifier {
  // Integration with Provider for state management
}

// Usage with Riverpod
final formControllerProvider = StateNotifierProvider<FormNotifier, FormState>((ref) {
  return FormNotifier();
});
```

#### 5.2 GetX Integration Package
```dart
// formix_getx
class GetXFormController extends GetxController {
  final Rx<FieldValidationState> fieldState = FieldValidationState().obs;
  
  void validateField(String fieldName, String value) {
    // GetX integration
  }
}
```

#### 5.3 Bloc Integration Package
```dart
// formix_bloc
class FormBloc extends Bloc<FormEvent, FormState> {
  FormBloc() : super(FormInitial()) {
    on<ValidateFieldEvent>(_onValidateField);
  }

  Future<void> _onValidateField(
    ValidateFieldEvent event,
    Emitter<FormState> emit,
  ) async {
    // Bloc event handling
  }
}
```

#### 5.4 GraphQL Input Validation
```dart
// formix_graphql
class GraphQLInputValidator<T, E> extends Formix<T, E> {
  // Validate GraphQL input types
  // Auto-generate from GraphQL schemas
}
```

#### 5.5 JSON Schema Validators
```dart
// formix_json_schema
class JsonSchemaValidator extends Formix<Map<String, dynamic>, ValidationError> {
  JsonSchemaValidator(this.schema);
  
  final Map<String, dynamic> schema;

  @override
  ValidationResult<Map<String, dynamic>, ValidationError> validate(
    Map<String, dynamic> value,
  ) {
    // Validate against JSON schema
  }
}
```

---

## Package Structure Changes

### Current → Recommended Migration

```diff
formix/
├── packages/
│   ├── formix_core/                 # ✓ Keep as-is
│   ├── formix_flutter/              # ✓ Keep, slim down
│   ├── formix_string/               # ✓ Enhance significantly
│   ├── formix_number/               # ✓ Enhance
│   │
│   ├── formix_date/                 # NEW Phase 1
│   ├── formix_testing/              # NEW Phase 1
│   ├── formix_localization/         # NEW Phase 1
│   ├── formix_async/                # NEW Phase 1
│   │
│   ├── formix_flutter_form/         # NEW Phase 2
│   ├── formix_debug/                # NEW Phase 3
│   ├── formix_codegen/              # NEW Phase 3
│   ├── formix_api/                  # NEW Phase 3
│   ├── formix_benchmarks/           # NEW Phase 4
│   │
│   ├── formix_provider/             # NEW Phase 5
│   ├── formix_getx/                 # NEW Phase 5
│   ├── formix_bloc/                 # NEW Phase 5
│   ├── formix_graphql/              # NEW Phase 5
│   └── formix_json_schema/          # NEW Phase 5
│
├── docs/
│   ├── getting-started.md           # NEW
│   ├── api-reference.md             # NEW
│   ├── recipe-book.md               # NEW
│   ├── performance-guide.md         # NEW
│   ├── architecture.md              # NEW
│   └── migration/
│       ├── v2-to-v3.md              # NEW
│       └── v1-to-v2.md              # MAINTAIN
│
├── examples/
│   ├── flutter_example/             # ✓ Keep & enhance
│   ├── basic_form/                  # NEW
│   ├── registration_flow/           # NEW
│   ├── dynamic_forms/               # NEW
│   └── server_example/              # NEW
│
└── CHANGELOG.md                     # ✓ Update regularly
```

### Melos Configuration Update
```yaml
# melos.yaml
packages:
  - 'packages/**'

command:
  clean:
    hooks:
      post: melos exec -- "rm -rf .dart_tool build"

scripts:
  test: melos exec -- dart test
  test:coverage: melos exec -- dart pub global run coverage:test_with_coverage
  format: melos exec -- dart format lib test
  analyze: melos exec -- dart analyze
  publish:dry: melos publish --dry-run
  bootstrap:all: melos bootstrap
```

---

## Migration Guide

### For Users (v2 → v3)

#### 1. Dependency Updates
```yaml
# pubspec.yaml

# Old
dependencies:
  formix_core: ^2.0.0
  formix_flutter: ^2.0.0
  formix_string: ^2.0.0
  formix_number: ^2.0.0

# New (backward compatible)
dependencies:
  formix_core: ^3.0.0
  formix_flutter: ^3.0.0
  formix_string: ^3.0.0
  formix_number: ^3.0.0
  formix_date: ^3.0.0           # Optional: new
  formix_async: ^3.0.0          # Optional: new
  formix_flutter_form: ^3.0.0   # Optional: new
```

#### 2. API Changes (Minimal)

**New AsyncFormix Support:**
```dart
// Old - still works
final validator = Validate.all<String, String>([
  StringRules.required(error: 'Required'),
  StringRules.email(error: 'Invalid'),
]);

// New - async support
final asyncValidator = AsyncRuleBuilder<String, String>()
  .add(StringRules.required(error: 'Required'))
  .add(AsyncRule(
    validator: (email) => checkEmailAvailable(email),
    error: 'Email already used',
  ))
  .build();

// Usage remains similar
final result = await asyncValidator.validateAsync('test@example.com');
```

#### 3. Flutter Integration Upgrade

```dart
// Old - still works
TextFormField(
  validator: emailValidator.toFieldValidator(),
)

// New - form controller approach (recommended)
final controller = FormController();
controller.registerField('email', emailValidator);

FormixTextField(
  controller: controller,
  fieldName: 'email',
  validator: emailValidator,
  labelText: 'Email',
)
```

---

## Success Metrics

### Code Quality
- [ ] Minimum 85% test coverage
- [ ] Zero analyzer warnings
- [ ] 100% documented public API
- [ ] Performance regression < 5%

### Community Adoption
- [ ] 1,000+ GitHub stars
- [ ] 50,000+ pub points
- [ ] Active community on Discord (100+ members)
- [ ] 20+ community-contributed examples

### Developer Experience
- [ ] < 30 second initial setup time
- [ ] < 2 minute learning curve for basic usage
- [ ] < 5 minute advanced form setup
- [ ] Zero production runtime errors (in v3)

---

## Risk Analysis & Mitigation

### Risk 1: Too Many New Packages
**Mitigation**: Use modular imports, clear dependency graph, version alignment

### Risk 2: Async Complexity
**Mitigation**: Start with simple patterns, extensive documentation, helper classes

### Risk 3: Breaking Changes
**Mitigation**: Maintain v2 compatibility layer, gradual deprecation, clear migration guides

### Risk 4: Performance Regression
**Mitigation**: Continuous benchmarking, performance tests, optimization focus

### Risk 5: Maintenance Burden
**Mitigation**: Clear contribution guidelines, automated testing, strong documentation

---

## Timeline Summary

| Phase | Duration | Target Week | Key Deliverables |
|-------|----------|-------------|-----------------|
| 1 | 4 weeks | 1-4 | Enhanced rules, async support, testing, localization |
| 2 | 4 weeks | 5-8 | Form state management, form builder, cross-field validation |
| 3 | 4 weeks | 9-12 | Code generation, API rules, performance tools, debug utils |
| 4 | 4 weeks | 13-16 | Documentation, examples, benchmarks, community setup |
| 5 | Ongoing | 17+ | Advanced integrations (Provider, Bloc, GetX, GraphQL) |

**Total Active Development**: 16 weeks (4 months)  
**Continuous**: Community support, bug fixes, minor enhancements

---

## Conclusion

Formix has a strong foundation with excellent type-safety and composition patterns. This roadmap strategically enhances the library while maintaining backward compatibility. By executing these phases:

1. **Phase 1** establishes a comprehensive rules ecosystem
2. **Phase 2** makes Flutter integration seamless
3. **Phase 3** adds production-grade features
4. **Phase 4** enables community growth
5. **Phase 5** creates state management ecosystem bridges

The result will be a best-in-class validation framework that rivals industry leaders while leveraging Dart's type system advantages.

**Next Steps**:
1. Prioritize Phase 1 high-impact items
2. Establish community feedback channels
3. Create GitHub project board for tracking
4. Begin Phase 1 development
5. Engage community in early RFC process

---

## Appendix: Detailed Implementation Checklists

### Phase 1 Checklist
- [ ] Enhanced StringRules (URL, phone, UUID, etc.)
- [ ] Enhanced NumberRules (even, odd, prime, etc.)
- [ ] New DateRules package
- [ ] AsyncFormix implementation
- [ ] Testing utilities package
- [ ] Localization support
- [ ] Comprehensive unit tests (>85% coverage)
- [ ] Updated documentation

### Phase 2 Checklist
- [ ] FormController implementation
- [ ] FormixTextField widget
- [ ] FormBuilder widget
- [ ] Cross-field validation support
- [ ] Reactive form support (ValueNotifier-based)
- [ ] Integration examples
- [ ] Widget tests
- [ ] Performance optimization

### Phase 3 Checklist
- [ ] Code generation with build_runner
- [ ] API rules package
- [ ] CachedValidator & ProfilingValidator
- [ ] DebugValidator & tree visualizer
- [ ] Benchmarking suite
- [ ] Performance tests
- [ ] Advanced documentation
- [ ] Real-world examples

### Phase 4 Checklist
- [ ] API reference documentation
- [ ] Getting started guide
- [ ] Recipe book (10+ recipes)
- [ ] Architecture deep-dive
- [ ] Migration guides
- [ ] Example applications (5+)
- [ ] Video tutorials (3+)
- [ ] GitHub discussions setup

### Phase 5 Checklist
- [ ] Provider integration
- [ ] GetX integration
- [ ] Bloc integration
- [ ] GraphQL support
- [ ] JSON Schema validation
- [ ] Integration tests
- [ ] Community contributions
- [ ] Ecosystem documentation

---

**Document Version**: 3.0  
**Created**: January 20, 2026  
**Author**: Senior Flutter Developer Review  
**Status**: Ready for Implementation
