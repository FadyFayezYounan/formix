# Formix - Product Requirements Document (PRD)

## Executive Summary

**Formix** is a type-safe, functional validation framework for Dart and Flutter applications. After a comprehensive code review, this PRD outlines the current state, identified gaps, and a phased roadmap for enhancement.

### Current State Assessment

| Category | Grade | Notes |
|----------|-------|-------|
| Code Quality | A | Clean, well-documented, idiomatic Dart |
| Architecture | A | Excellent modular design, pure functional approach |
| Completeness | B+ | Core solid, missing async & form-level features |
| Test Coverage | B | Good foundation, gaps in edge cases |
| Production Readiness | B+ | Ready for basic use, needs polish for enterprise |

### Key Strengths
- Pure functional, immutable design
- Type-safe generics with sealed classes (Dart 3.0+)
- Zero dependencies in core package
- Excellent composability (AllOf, AnyOf, Chain, etc.)
- Clean monorepo structure with Melos

### Critical Gaps Identified
1. **No async validation support** - Can't validate against APIs/databases
2. **No form-level state management** - Only individual field validators
3. **No cross-field validation** - Can't validate field A based on field B
4. **Incomplete implementations** - `MapValue` class is broken
5. **Basic string validation** - Email/URL regex not RFC-compliant
6. **Limited Flutter integration** - Only shows first error

---

## Vision & Goals

### Vision
Make Formix the **gold standard** for form validation in Dart/Flutter - combining type safety, developer experience, and production-grade features.

### Goals
1. **Enterprise-Ready**: Support async, cross-field, and complex validation scenarios
2. **Developer Experience**: Fluent API, excellent docs, and IDE support
3. **Performance**: Optimized for real-world form scenarios
4. **Ecosystem**: Integrate with popular state management solutions
5. **Reliability**: Comprehensive test coverage (>90%)

---

## Phase 1: Foundation & Critical Fixes
**Priority: CRITICAL** | **Timeline: v0.2.0**

### 1.1 Fix Broken Implementations

#### 1.1.1 Remove or Fix `MapValue` Class
**File**: [composite/map_value.dart](packages/formix_core/lib/src/composite/map_value.dart)

**Problem**: The class name suggests value transformation but it doesn't transform:
```dart
// Current: Returns TIn, not TOut - misleading
class MapValue<TIn, TOut, E> extends Formix<TIn, E>
```

**Solution**: Either:
- **Option A (Recommended)**: Remove `MapValue` entirely, rely on `Transform`
- **Option B**: Fix to actually transform values

**Acceptance Criteria**:
- [ ] Decide on approach and implement
- [ ] Update exports if removing
- [ ] Add/update tests

---

#### 1.1.2 Fix Unsafe Cast in `AnyOf`
**File**: [composite/any_of.dart](packages/formix_core/lib/src/composite/any_of.dart)

**Problem**: Unsafe cast when fallbackError is null:
```dart
return Invalid(fallbackError ?? lastError as E);  // Unsafe!
```

**Solution**:
```dart
// Safe approach
if (lastError != null) {
  return Invalid(fallbackError ?? lastError);
}
throw StateError('AnyOf requires at least one validator or a fallbackError');
```

**Acceptance Criteria**:
- [ ] Fix unsafe cast
- [ ] Add proper null handling
- [ ] Add test for edge case

---

### 1.2 Improve String Validation Rules

#### 1.2.1 RFC-Compliant Email Validation
**File**: [string_rules.dart](packages/formix_string/lib/src/string_rules.dart)

**Problem**: Current regex is too basic for production:
```dart
// Current - misses many valid emails
static final _emailPattern = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
```

**Solution**: Implement RFC 5322 compliant validation or document limitations clearly:
```dart
/// Validates email format.
///
/// **Note**: Uses simplified validation suitable for most use cases.
/// For strict RFC 5322 compliance, use [emailStrict] or a dedicated package.
static Rule<String, E> email<E>(E error) => ...

/// Strict RFC 5322 email validation.
static Rule<String, E> emailStrict<E>(E error) => ...
```

**Acceptance Criteria**:
- [ ] Add `emailStrict()` with comprehensive regex
- [ ] Document limitations of `email()`
- [ ] Add test cases for edge cases (internationalized emails, etc.)

---

#### 1.2.2 Improved URL Validation
**Problem**: Current validation may be too strict or too loose depending on use case.

**Solution**: Provide variants:
```dart
static Rule<String, E> url<E>(E error)           // Current - requires scheme & authority
static Rule<String, E> urlWithScheme<E>(E error, {List<String> allowedSchemes = const ['http', 'https']})
static Rule<String, E> urlRelative<E>(E error)   // Allows relative URLs
```

**Acceptance Criteria**:
- [ ] Add URL variants
- [ ] Document each variant's behavior
- [ ] Add comprehensive tests

---

#### 1.2.3 Extend Special Characters
**Problem**: Current special char list is incomplete:
```dart
// Current
static final _specialCharPattern = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
```

**Solution**:
```dart
// Extended - includes all common special chars
static final _specialCharPattern = RegExp(r'''[!@#$%^&*()\-_=+\[\]{};':"\\|,.<>\/?`~]''');

// Or make it configurable
static Rule<String, E> hasSpecialChar<E>(E error, {String? pattern}) => ...
```

**Acceptance Criteria**:
- [ ] Extend default pattern
- [ ] Allow custom pattern parameter
- [ ] Update tests

---

### 1.3 Test Coverage Expansion

**Target**: 90%+ code coverage

#### Missing Test Cases
| Component | Missing Tests |
|-----------|--------------|
| `Transform` | All cases |
| `Recover` | Edge cases, error types |
| `MapValue` | All (if kept) |
| `InvalidAll` | Error collection flows |
| `AnyOf` | Null fallback edge case |
| String Rules | Edge cases (unicode, etc.) |
| Number Rules | Boundary conditions |

**Acceptance Criteria**:
- [ ] Add Transform validator tests
- [ ] Add Recover edge case tests
- [ ] Add InvalidAll flow tests
- [ ] Add property-based tests for ranges/bounds
- [ ] Coverage report shows >90%

---

### 1.4 Documentation Improvements

#### 1.4.1 Architecture Document
Create `docs/ARCHITECTURE.md` covering:
- Package structure diagram
- Data flow diagrams
- Extension points
- Design decisions rationale

#### 1.4.2 API Documentation Gaps
- Add `@example` to all public APIs
- Document error handling patterns
- Add "When to use" guidance for each validator type

**Acceptance Criteria**:
- [ ] Architecture doc created
- [ ] All public APIs have examples
- [ ] README updated with architecture overview

---

## Phase 2: Async Validation Support
**Priority: HIGH** | **Timeline: v0.3.0**

### 2.1 Async Validator Infrastructure

#### 2.1.1 Core Async Types
**New File**: `packages/formix_core/lib/src/async/`

```dart
/// Async validation result
typedef AsyncValidationResult<T, E> = Future<ValidationResult<T, E>>;

/// Base async validator
abstract class AsyncFormix<T, E> {
  AsyncValidationResult<T, E> validate(T value);
}

/// Async rule implementation
abstract class AsyncRule<T, E> extends AsyncFormix<T, E> {
  const AsyncRule();
}

/// Predicate-based async rule
class AsyncPredicateRule<T, E> extends AsyncRule<T, E> {
  final Future<bool> Function(T value) predicate;
  final E error;

  const AsyncPredicateRule(this.predicate, this.error);

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    final isValid = await predicate(value);
    return isValid ? Valid(value) : Invalid(error);
  }
}
```

**Acceptance Criteria**:
- [ ] AsyncFormix interface defined
- [ ] AsyncRule base class implemented
- [ ] AsyncPredicateRule implemented
- [ ] Full test coverage

---

#### 2.1.2 Async Composite Validators

```dart
/// Async version of AllOf - validates all async rules
class AsyncAllOf<T, E> extends AsyncFormix<T, E> { ... }

/// Async version of AnyOf - first valid wins
class AsyncAnyOf<T, E> extends AsyncFormix<T, E> { ... }

/// Mixed sync/async chain
class AsyncChain<TIn, TOut, E> extends AsyncFormix<TIn, E> { ... }
```

**Acceptance Criteria**:
- [ ] AsyncAllOf with fail-fast and collect variants
- [ ] AsyncAnyOf implemented
- [ ] AsyncChain for mixed validation
- [ ] Proper cancellation support

---

#### 2.1.3 Async Extensions

```dart
extension AsyncFormixExtensions<T, E> on AsyncFormix<T, E> {
  AsyncFormix<T, E> andThen(AsyncFormix<T, E> other) => ...
  AsyncFormix<T, E> withTimeout(Duration timeout, {E? timeoutError}) => ...
  AsyncFormix<T, E> debounce(Duration duration) => ...
}

extension SyncToAsyncExtension<T, E> on Formix<T, E> {
  AsyncFormix<T, E> toAsync() => ...
}
```

**Acceptance Criteria**:
- [ ] Fluent async extensions
- [ ] Timeout support
- [ ] Debounce for real-time validation
- [ ] Sync-to-async bridge

---

### 2.2 Flutter Async Integration

#### 2.2.1 Async Field Validator

```dart
extension AsyncFormixFlutterExtension<E> on AsyncFormix<String, E> {
  /// Creates a stateful async validator for TextFormField
  AsyncFieldValidator<E> toAsyncFieldValidator({
    String Function(E error)? formatter,
    Duration debounce = const Duration(milliseconds: 300),
    String? validatingMessage,
  });
}

class AsyncFieldValidator<E> {
  final Stream<String?> validationStream;
  final bool isValidating;

  String? get currentError;
  void dispose();
}
```

**Acceptance Criteria**:
- [ ] Async field validator widget/helper
- [ ] Debounced validation
- [ ] Loading state exposure
- [ ] Proper cleanup/disposal

---

### 2.3 Common Async Rules

```dart
class AsyncStringRules {
  /// Validates uniqueness against a data source
  static AsyncRule<String, E> unique<E>(
    Future<bool> Function(String value) checkUnique,
    E error,
  ) => ...

  /// Server-side validation
  static AsyncRule<String, E> serverValidate<E>(
    Future<E?> Function(String value) validate,
  ) => ...
}
```

**Acceptance Criteria**:
- [ ] Uniqueness check rule
- [ ] Server validation rule
- [ ] Caching decorator for expensive checks
- [ ] Examples in documentation

---

## Phase 3: Form-Level State Management
**Priority: HIGH** | **Timeline: v0.4.0**

### 3.1 Form Controller

#### 3.1.1 Core Form Controller

```dart
/// Manages form state and validation
class FormixController<E> extends ChangeNotifier {
  final Map<String, FieldController<dynamic, E>> _fields = {};

  /// Register a field with its validator
  FieldController<T, E> registerField<T>(
    String name,
    Formix<T, E> validator, {
    T? initialValue,
  });

  /// Validate all fields
  Future<FormValidationResult<E>> validateAll();

  /// Check if form is valid (without triggering validation)
  bool get isValid;

  /// Get all current errors
  Map<String, List<E>> get errors;

  /// Reset form to initial state
  void reset();

  /// Dispose all resources
  @override
  void dispose();
}
```

---

#### 3.1.2 Field Controller

```dart
class FieldController<T, E> extends ValueNotifier<T?> {
  final String name;
  final Formix<T, E> validator;

  ValidationResult<T, E>? _lastResult;

  /// Current validation errors
  List<E> get errors;

  /// Whether field has been touched (focused then blurred)
  bool get touched;

  /// Whether field value has changed from initial
  bool get dirty;

  /// Validate this field
  ValidationResult<T, E> validate();

  /// Mark as touched
  void markTouched();

  /// Reset to initial value
  void reset();
}
```

**Acceptance Criteria**:
- [ ] FormixController implemented
- [ ] FieldController implemented
- [ ] Proper lifecycle management
- [ ] Change notification for UI updates
- [ ] Full test coverage

---

### 3.2 Cross-Field Validation

#### 3.2.1 Cross-Field Validator

```dart
/// Validates a field based on other field values
class CrossFieldValidator<T, E> extends Formix<T, E> {
  final String fieldName;
  final List<String> dependsOn;
  final ValidationResult<T, E> Function(T value, Map<String, dynamic> otherValues) validator;

  const CrossFieldValidator({
    required this.fieldName,
    required this.dependsOn,
    required this.validator,
  });
}

// Usage example:
final passwordConfirmValidator = CrossFieldValidator<String, String>(
  fieldName: 'confirmPassword',
  dependsOn: ['password'],
  validator: (value, others) {
    if (value != others['password']) {
      return Invalid('Passwords do not match');
    }
    return Valid(value);
  },
);
```

---

#### 3.2.2 Form-Level Rules

```dart
class FormRules {
  /// At least one of the specified fields must have a value
  static FormRule<E> atLeastOne<E>(List<String> fields, E error) => ...

  /// All specified fields must have the same value
  static FormRule<E> allEqual<E>(List<String> fields, E error) => ...

  /// Custom form-level validation
  static FormRule<E> custom<E>(
    bool Function(Map<String, dynamic> values) predicate,
    E error,
  ) => ...
}
```

**Acceptance Criteria**:
- [ ] CrossFieldValidator implemented
- [ ] Form-level rules implemented
- [ ] Dependency tracking for re-validation
- [ ] Examples for common patterns

---

### 3.3 Flutter Form Widgets

#### 3.3.1 FormixForm Widget

```dart
class FormixForm<E> extends StatefulWidget {
  final FormixController<E> controller;
  final Widget child;
  final VoidCallback? onSubmit;
  final AutovalidateMode autovalidateMode;

  const FormixForm({
    required this.controller,
    required this.child,
    this.onSubmit,
    this.autovalidateMode = AutovalidateMode.disabled,
  });
}
```

#### 3.3.2 FormixField Widget

```dart
class FormixField<T, E> extends StatelessWidget {
  final String name;
  final Widget Function(FieldController<T, E> controller) builder;

  const FormixField({
    required this.name,
    required this.builder,
  });
}
```

**Acceptance Criteria**:
- [ ] FormixForm widget implemented
- [ ] FormixField widget implemented
- [ ] Auto-validation modes
- [ ] Keyboard handling (next field, submit)
- [ ] Comprehensive examples

---

## Phase 4: Developer Experience & Ecosystem
**Priority: MEDIUM** | **Timeline: v0.5.0**

### 4.1 Internationalization (i18n) Support

#### 4.1.1 Error Message System

```dart
/// Interface for error message providers
abstract class FormixMessageProvider<E> {
  String getMessage(E error, {Map<String, dynamic>? params});
}

/// Built-in parameterized error type
class FormixError {
  final String code;
  final Map<String, dynamic> params;

  const FormixError(this.code, [this.params = const {}]);
}

/// Predefined error codes
class FormixErrorCodes {
  static const required = 'validation.required';
  static const minLength = 'validation.minLength';
  static const maxLength = 'validation.maxLength';
  static const email = 'validation.email';
  // ...
}
```

#### 4.1.2 Message Provider Implementation

```dart
/// JSON-based message provider
class JsonMessageProvider extends FormixMessageProvider<FormixError> {
  final Map<String, Map<String, String>> _messages; // locale -> code -> message
  final String defaultLocale;

  String getMessage(FormixError error, {String? locale}) {
    final template = _messages[locale ?? defaultLocale]?[error.code];
    return _interpolate(template, error.params);
  }
}
```

**Acceptance Criteria**:
- [ ] Error message abstraction
- [ ] Built-in parameterized errors
- [ ] JSON message provider
- [ ] Example with flutter_localizations
- [ ] Documentation for i18n setup

---

### 4.2 Additional Validation Rules

#### 4.2.1 String Rules Expansion

```dart
class StringRulesV2 {
  // Credit card
  static Rule<String, E> creditCard<E>(E error) => ...
  static Rule<String, E> creditCardType<E>(CardType type, E error) => ...

  // Phone
  static Rule<String, E> phone<E>(E error) => ...
  static Rule<String, E> phoneWithCountry<E>(String countryCode, E error) => ...

  // Identifiers
  static Rule<String, E> uuid<E>(E error) => ...
  static Rule<String, E> slug<E>(E error) => ...

  // Security
  static Rule<String, E> strongPassword<E>(E error, {
    int minLength = 8,
    bool requireUppercase = true,
    bool requireLowercase = true,
    bool requireDigit = true,
    bool requireSpecial = true,
  }) => ...

  // Text
  static Rule<String, E> noWhitespace<E>(E error) => ...
  static Rule<String, E> singleLine<E>(E error) => ...
  static Rule<String, E> trimmed<E>(E error) => ...
}
```

#### 4.2.2 Date/Time Rules Package

**New Package**: `formix_datetime`

```dart
class DateTimeRules {
  static Rule<DateTime, E> after<E>(DateTime date, E error) => ...
  static Rule<DateTime, E> before<E>(DateTime date, E error) => ...
  static Rule<DateTime, E> between<E>(DateTime start, DateTime end, E error) => ...
  static Rule<DateTime, E> future<E>(E error) => ...
  static Rule<DateTime, E> past<E>(E error) => ...
  static Rule<DateTime, E> weekday<E>(List<int> allowedDays, E error) => ...
  static Rule<DateTime, E> businessDay<E>(E error) => ...
}
```

#### 4.2.3 Collection Rules Package

**New Package**: `formix_collection`

```dart
class ListRules<T> {
  static Rule<List<T>, E> notEmpty<T, E>(E error) => ...
  static Rule<List<T>, E> minItems<T, E>(int min, E error) => ...
  static Rule<List<T>, E> maxItems<T, E>(int max, E error) => ...
  static Rule<List<T>, E> unique<T, E>(E error) => ...
  static Rule<List<T>, E> allMatch<T, E>(Formix<T, E> itemValidator) => ...
  static Rule<List<T>, E> anyMatch<T, E>(Formix<T, E> itemValidator, E error) => ...
}

class MapRules<K, V> {
  static Rule<Map<K, V>, E> notEmpty<K, V, E>(E error) => ...
  static Rule<Map<K, V>, E> hasKey<K, V, E>(K key, E error) => ...
  static Rule<Map<K, V>, E> hasKeys<K, V, E>(List<K> keys, E error) => ...
}
```

**Acceptance Criteria**:
- [ ] Extended string rules
- [ ] formix_datetime package
- [ ] formix_collection package
- [ ] Full test coverage
- [ ] Documentation and examples

---

### 4.3 State Management Integrations

#### 4.3.1 Riverpod Integration

**New Package**: `formix_riverpod`

```dart
/// Provider for form controller
final formControllerProvider = Provider.family<FormixController, String>((ref, formId) {
  final controller = FormixController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// Extension for easy field registration
extension FormixRiverpodExtension on WidgetRef {
  FieldController<T, E> useFormixField<T, E>(
    String formId,
    String fieldName,
    Formix<T, E> validator,
  ) => ...
}
```

#### 4.3.2 Bloc Integration

**New Package**: `formix_bloc`

```dart
abstract class FormixBloc<E> extends Bloc<FormixEvent, FormixState<E>> {
  final FormixController<E> controller;

  // Events: FieldChanged, FieldTouched, FormSubmitted, FormReset
  // States: FormInitial, FormValidating, FormValid, FormInvalid
}
```

**Acceptance Criteria**:
- [ ] Riverpod integration package
- [ ] Bloc integration package
- [ ] Examples for each integration
- [ ] Documentation

---

### 4.4 Developer Tooling

#### 4.4.1 Validation Debugging

```dart
/// Debug extension for development
extension FormixDebugExtension<T, E> on Formix<T, E> {
  Formix<T, E> debug({String? label, void Function(T value, ValidationResult<T, E> result)? onValidate}) => ...
}
```

#### 4.4.2 Performance Monitoring

```dart
class FormixMetrics {
  static void enable();
  static void disable();

  /// Get validation timing stats
  static Map<String, Duration> getTimings();

  /// Get validation call counts
  static Map<String, int> getCounts();
}
```

**Acceptance Criteria**:
- [ ] Debug extension
- [ ] Performance metrics (dev only)
- [ ] Integration with Flutter DevTools (stretch goal)

---

## Phase 5: Performance & Polish
**Priority: MEDIUM** | **Timeline: v1.0.0**

### 5.1 Performance Optimizations

#### 5.1.1 Memoization

```dart
extension FormixMemoizeExtension<T, E> on Formix<T, E> {
  /// Cache validation results for identical inputs
  Formix<T, E> memoize({int maxSize = 100}) => MemoizedValidator(this, maxSize);
}
```

#### 5.1.2 Validator Fusion

Optimize chains of validators to reduce object allocations:

```dart
// Before: Creates 3 validator objects
StringRules.required(err1)
  .andThen(StringRules.minLength(3, err2))
  .andThen(StringRules.maxLength(50, err3));

// After: Fuses into single optimized validator internally
```

**Acceptance Criteria**:
- [ ] Memoization extension
- [ ] Validator fusion for common patterns
- [ ] Benchmarks showing improvement
- [ ] No breaking API changes

---

### 5.2 Comprehensive Examples

#### 5.2.1 Example App Expansion

Current: Basic form example
Target: Comprehensive showcase including:
- [ ] Registration form with async username check
- [ ] Multi-step wizard form
- [ ] Dynamic form (add/remove fields)
- [ ] Cross-field validation example
- [ ] i18n example
- [ ] State management examples (Riverpod, Bloc)

---

### 5.3 Documentation Site

- [ ] Dedicated documentation site (docusaurus or similar)
- [ ] Interactive examples
- [ ] API reference
- [ ] Migration guides
- [ ] Cookbook with common patterns

---

## Package Structure (Final)

```
formix/
├── packages/
│   ├── formix_core/           # Core validation logic (0 deps)
│   ├── formix_async/          # Async validation (Phase 2)
│   ├── formix_string/         # String rules
│   ├── formix_number/         # Number rules
│   ├── formix_datetime/       # DateTime rules (Phase 4)
│   ├── formix_collection/     # List/Map rules (Phase 4)
│   ├── formix_flutter/        # Flutter integration
│   ├── formix_form/           # Form controller (Phase 3)
│   ├── formix_riverpod/       # Riverpod integration (Phase 4)
│   ├── formix_bloc/           # Bloc integration (Phase 4)
│   └── formix/                # Meta-package (exports all)
├── examples/
│   ├── flutter_example/       # Comprehensive Flutter examples
│   └── dart_example/          # Pure Dart examples
├── docs/
│   ├── ARCHITECTURE.md
│   ├── MIGRATION.md
│   └── COOKBOOK.md
└── tools/
    └── benchmarks/
```

---

## Success Metrics

### Phase 1 (v0.2.0)
- [ ] 0 known bugs
- [ ] 90%+ test coverage
- [ ] All public APIs documented with examples

### Phase 2 (v0.3.0)
- [ ] Async validation fully functional
- [ ] <100ms validation latency for typical forms

### Phase 3 (v0.4.0)
- [ ] Form-level state management complete
- [ ] Example app showcases all features

### Phase 4 (v0.5.0)
- [ ] 3+ state management integrations
- [ ] i18n support complete
- [ ] 50+ validation rules available

### Phase 5 (v1.0.0)
- [ ] Production-ready stability
- [ ] Comprehensive documentation site
- [ ] Community adoption (pub.dev likes/popularity)

---

## Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Scope creep | Medium | High | Strict phase boundaries, MVP focus |
| Breaking changes | Medium | High | Semantic versioning, migration guides |
| Performance issues | Low | Medium | Benchmarks, profiling before release |
| Async complexity | Medium | Medium | Thorough testing, clear documentation |
| Low adoption | Medium | Medium | Quality docs, examples, community engagement |

---

## Appendix: API Design Principles

1. **Type Safety First**: Leverage Dart's type system fully
2. **Composition Over Inheritance**: Small, composable validators
3. **Fail-Fast Default**: Return first error unless explicitly collecting
4. **Immutability**: All validators and results are immutable
5. **Zero Magic**: No hidden behavior, explicit configuration
6. **Framework Agnostic Core**: Flutter is optional, core works anywhere
7. **Progressive Disclosure**: Simple API surface, advanced features discoverable

---

*Document Version: 1.0*
*Last Updated: 2025-01-20*
*Author: Code Review Analysis*
