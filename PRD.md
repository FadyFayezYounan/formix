# Formix - Product Requirements Document (PRD)

## Document Information
- **Version**: 1.0
- **Date**: January 20, 2026
- **Author**: Senior Flutter Developer Review
- **Status**: Draft

---

## Executive Summary

Formix is a generic, type-safe validation ecosystem for Dart with Flutter integration. After a comprehensive code review, this PRD outlines the current state analysis, architectural strengths/weaknesses, and a phased roadmap for enhancements prioritized by impact and complexity.

---

## 1. Current State Analysis

### 1.1 Architecture Overview

The current structure follows a modular monorepo approach using Melos:

```
formix/
├── packages/
│   ├── formix_core/      # Core validation engine
│   ├── formix_flutter/   # Flutter adapters
│   ├── formix_string/    # String validation rules
│   └── formix_number/    # Number validation rules
└── examples/
    └── flutter_example/  # Demo app
```

### 1.2 Strengths ✅

| Category | Strength |
|----------|----------|
| **Type Safety** | Full generic support for `<T, E>` enabling custom error types (String, enum, sealed class) |
| **Composability** | Excellent functional composition with `andThen`, `when`, `optional`, `mapError` |
| **Sealed Classes** | Modern Dart 3 pattern matching with `Valid`, `Invalid`, `InvalidAll` |
| **Fail Fast/Collect** | Flexibility to choose between `AllOf` (fail fast) and `AllOfCollect` (gather all errors) |
| **Extensibility** | Easy to create custom rules by extending `Rule<T, E>` |
| **Documentation** | Good inline documentation with examples |
| **Flutter Integration** | Clean `toFieldValidator()` extension with `NullPolicy` handling |
| **i18n Ready** | Error types support localization patterns (demonstrated in example) |

### 1.3 Weaknesses & Technical Debt ⚠️

| Category | Issue | Impact | Priority |
|----------|-------|--------|----------|
| **Async Support** | No async validation (API calls, database checks) | High | P0 |
| **Form State Management** | No built-in form-level state management | High | P1 |
| **Cross-Field Validation** | No native support for field dependencies | High | P1 |
| **Debouncing** | No built-in debounce for real-time validation | Medium | P2 |
| **Caching** | No memoization for expensive validations | Medium | P2 |
| **Error Aggregation** | `InvalidAll` returns flat list, no field context | Medium | P2 |
| **Validation Context** | No way to pass external context to validators | Medium | P2 |
| **DateTime Rules** | Missing `formix_datetime` package | Medium | P3 |
| **List/Collection Rules** | Missing `formix_collection` package | Medium | P3 |
| **Testing Utilities** | No test helpers or matchers | Low | P3 |
| **DevTools** | No debugging/logging utilities | Low | P4 |

### 1.4 Code Quality Issues

1. **Duplicate Logic in `extensions.dart`**
   - `Validate.all()` duplicates `AllOf` constructor functionality
   - `_defaultIsEmpty` could be more comprehensive

2. **Missing `const` constructors**
   - Some classes could benefit from `const` where applicable

3. **Inconsistent Error Handling**
   - `AnyOf` with empty list returns `Valid` silently - should this be configurable?

4. **`MapValue` class is unused**
   - The class exists but the mapper result is never used in the output

---

## 2. Enhancement Roadmap

### Phase 0: Critical Foundation (P0) 🚨
**Timeline**: 1-2 weeks
**Goal**: Enable async validation - a must-have for real-world apps

#### 2.0.1 Async Validation Support

```dart
// New async base class
abstract class AsyncFormix<T, E> {
  const AsyncFormix();
  Future<ValidationResult<T, E>> validate(T value);
}

// Async rule implementation
class AsyncPredicateRule<T, E> extends AsyncFormix<T, E> {
  const AsyncPredicateRule({required this.predicate, required this.error});
  final Future<bool> Function(T value) predicate;
  final E error;
  
  @override
  Future<ValidationResult<T, E>> validate(T value) async {
    return await predicate(value) ? Valid(value) : Invalid(error);
  }
}
```

#### 2.0.2 Sync-to-Async Bridge

```dart
extension FormixAsyncExtension<T, E> on Formix<T, E> {
  AsyncFormix<T, E> toAsync() => _SyncToAsync(this);
}

// Compose sync and async validators
final validator = Validate.asyncAll<String, String>([
  StringRules.required(error: 'Required').toAsync(),
  AsyncPredicateRule(
    predicate: (email) => api.checkEmailAvailable(email),
    error: 'Email already taken',
  ),
]);
```

#### 2.0.3 Flutter Async Integration

```dart
extension AsyncFormixFlutterExtension<E> on AsyncFormix<String, E> {
  AsyncValidator<String> toAsyncFieldValidator({
    String Function(E error)? formatter,
    Duration debounce = const Duration(milliseconds: 300),
  });
}
```

---

### Phase 1: Form State Management (P1) 🎯
**Timeline**: 2-3 weeks
**Goal**: Complete form-level validation with cross-field support

#### 2.1.1 Form Schema Definition

```dart
// New package: formix_form
class FormSchema<E> {
  FormSchema({required this.fields, this.crossFieldValidators});
  
  final Map<String, Formix<dynamic, E>> fields;
  final List<CrossFieldValidator<E>>? crossFieldValidators;
  
  FormValidationResult<E> validate(Map<String, dynamic> values);
}

// Cross-field validation
class CrossFieldValidator<E> {
  const CrossFieldValidator({
    required this.fields,
    required this.validator,
    required this.error,
  });
  
  final List<String> fields;
  final bool Function(Map<String, dynamic> values) validator;
  final E error;
}

// Usage
final registrationForm = FormSchema<String>(
  fields: {
    'email': emailValidator,
    'password': passwordValidator,
    'confirmPassword': StringRules.required(error: 'Required'),
  },
  crossFieldValidators: [
    CrossFieldValidator(
      fields: ['password', 'confirmPassword'],
      validator: (v) => v['password'] == v['confirmPassword'],
      error: 'Passwords must match',
    ),
  ],
);
```

#### 2.1.2 FormValidationResult

```dart
sealed class FormValidationResult<E> {
  bool get isValid;
  Map<String, List<E>> get fieldErrors;
  List<E> get formErrors; // Cross-field errors
  
  E? getFirstError(String field);
  List<E> getAllErrors(String field);
}
```

#### 2.1.3 Flutter Form Integration

```dart
class FormixFormBuilder<E> extends StatefulWidget {
  const FormixFormBuilder({
    required this.schema,
    required this.builder,
    this.autoValidateMode = AutovalidateMode.onUserInteraction,
    this.onChanged,
    this.onSubmit,
  });
  
  final FormSchema<E> schema;
  final Widget Function(BuildContext, FormixFormState<E>) builder;
  // ...
}
```

---

### Phase 2: Developer Experience (P2) 🛠️
**Timeline**: 2 weeks
**Goal**: Improve ergonomics and performance

#### 2.2.1 Validation Context

```dart
// Pass external context to validators
abstract class ContextualFormix<T, E, C> {
  ValidationResult<T, E> validate(T value, C context);
}

// Usage: Password strength based on user type
final passwordRule = ContextualPredicateRule<String, String, UserType>(
  predicate: (password, userType) => switch (userType) {
    UserType.admin => password.length >= 12,
    UserType.user => password.length >= 8,
  },
  error: 'Password too weak for your role',
);
```

#### 2.2.2 Debounced Validation

```dart
extension DebouncedValidation<T, E> on Formix<T, E> {
  Stream<ValidationResult<T, E>> validateDebounced(
    Stream<T> values, {
    Duration duration = const Duration(milliseconds: 300),
  });
}
```

#### 2.2.3 Validation Caching/Memoization

```dart
class CachedValidator<T, E> extends Formix<T, E> {
  CachedValidator(this.validator, {this.maxCacheSize = 100});
  
  final Formix<T, E> validator;
  final int maxCacheSize;
  final _cache = <T, ValidationResult<T, E>>{};
  
  @override
  ValidationResult<T, E> validate(T value) {
    return _cache.putIfAbsent(value, () => validator.validate(value));
  }
}

// Extension
extension CachingExtension<T, E> on Formix<T, E> {
  Formix<T, E> cached({int maxSize = 100}) => CachedValidator(this, maxCacheSize: maxSize);
}
```

#### 2.2.4 Enhanced Error Types

```dart
// Rich error with field context
class FieldError<E> {
  const FieldError({required this.field, required this.error, this.metadata});
  
  final String field;
  final E error;
  final Map<String, dynamic>? metadata; // For interpolation
}

// Path-aware for nested objects
class PathError<E> {
  const PathError({required this.path, required this.error});
  
  final List<String> path; // ['user', 'address', 'zipCode']
  final E error;
  
  String get pathString => path.join('.');
}
```

---

### Phase 3: Extended Rule Packages (P3) 📦
**Timeline**: 2-3 weeks
**Goal**: Comprehensive built-in rules

#### 2.3.1 formix_datetime

```dart
abstract final class DateTimeRules {
  static Rule<DateTime, E> before<E>(DateTime date, {required E error});
  static Rule<DateTime, E> after<E>(DateTime date, {required E error});
  static Rule<DateTime, E> between<E>(DateTime start, DateTime end, {required E error});
  static Rule<DateTime, E> isWeekday<E>({required E error});
  static Rule<DateTime, E> isWeekend<E>({required E error});
  static Rule<DateTime, E> isFuture<E>({required E error});
  static Rule<DateTime, E> isPast<E>({required E error});
  static Rule<DateTime, E> isToday<E>({required E error});
  static Rule<DateTime, E> minAge<E>(int years, {required E error});
  static Rule<DateTime, E> maxAge<E>(int years, {required E error});
}
```

#### 2.3.2 formix_collection

```dart
abstract final class CollectionRules {
  static Rule<List<T>, E> notEmpty<T, E>({required E error});
  static Rule<List<T>, E> minLength<T, E>(int min, {required E error});
  static Rule<List<T>, E> maxLength<T, E>(int max, {required E error});
  static Rule<List<T>, E> unique<T, E>({required E error});
  static Rule<List<T>, E> contains<T, E>(T item, {required E error});
  static Rule<List<T>, E> every<T, E>(Formix<T, E> validator);
  static Rule<List<T>, E> some<T, E>(Formix<T, E> validator, {required E error});
  
  // Map rules
  static Rule<Map<K, V>, E> hasKey<K, V, E>(K key, {required E error});
  static Rule<Map<K, V>, E> hasValue<K, V, E>(V value, {required E error});
}
```

#### 2.3.3 formix_file (Flutter only)

```dart
abstract final class FileRules {
  static Rule<File, E> maxSize<E>(int bytes, {required E error});
  static Rule<File, E> extension<E>(List<String> allowed, {required E error});
  static Rule<File, E> mimeType<E>(List<String> allowed, {required E error});
  static Rule<XFile, E> maxSizeXFile<E>(int bytes, {required E error});
}
```

#### 2.3.4 formix_credit_card

```dart
abstract final class CreditCardRules {
  static Rule<String, E> validNumber<E>({required E error}); // Luhn algorithm
  static Rule<String, E> cardType<E>(List<CardType> allowed, {required E error});
  static Rule<String, E> validExpiry<E>({required E error});
  static Rule<String, E> validCVV<E>({required E error});
}
```

#### 2.3.5 Testing Utilities (formix_test)

```dart
// Custom matchers
expect(result, isValid);
expect(result, isInvalidWith('error message'));
expect(result, hasErrors(['error1', 'error2']));

// Test helpers
void expectValid<T, E>(Formix<T, E> validator, T value);
void expectInvalid<T, E>(Formix<T, E> validator, T value, {E? error});

// Property-based testing integration
class ValidatorProperty<T, E> {
  static void holds(Formix<T, E> validator, List<T> validCases, List<T> invalidCases);
}
```

---

### Phase 4: Advanced Features (P4) 🚀
**Timeline**: 3-4 weeks
**Goal**: Production-ready tooling and advanced use cases

#### 2.4.1 DevTools & Debugging

```dart
// Validation logger
class LoggingValidator<T, E> extends Formix<T, E> {
  LoggingValidator(this.validator, {this.name, this.logger});
  
  @override
  ValidationResult<T, E> validate(T value) {
    final start = DateTime.now();
    final result = validator.validate(value);
    final duration = DateTime.now().difference(start);
    
    logger?.call(ValidationLog(
      name: name,
      value: value,
      result: result,
      duration: duration,
    ));
    
    return result;
  }
}

// Flutter DevTools extension (future)
```

#### 2.4.2 Code Generation (formix_gen)

```dart
// Annotations for generating validators from models
@FormixValidatable()
class User {
  @Required(error: 'Name required')
  @MinLength(2, error: 'Too short')
  final String name;
  
  @Email(error: 'Invalid email')
  final String email;
  
  @Range(min: 18, max: 120, error: 'Invalid age')
  final int age;
}

// Generated: user_validator.formix.dart
final userValidator = Validate.all<User, String>([...]);
```

#### 2.4.3 Internationalization Package (formix_l10n)

```dart
// Pre-built error messages with ARB support
abstract final class StringRulesL10n {
  static Rule<String, String> required({required AppLocalizations l10n}) =>
    PredicateRule(
      predicate: (v) => v.isNotEmpty,
      error: l10n.validationRequired,
    );
  
  static Rule<String, String> email({required AppLocalizations l10n}) =>
    PredicateRule(
      predicate: (v) => _emailRegex.hasMatch(v),
      error: l10n.validationEmail,
    );
}
```

#### 2.4.4 Schema Validation (JSON/YAML)

```dart
// Define validators from JSON schema
final validator = FormixSchema.fromJson({
  'type': 'object',
  'properties': {
    'email': {'type': 'string', 'format': 'email'},
    'age': {'type': 'integer', 'minimum': 0, 'maximum': 150},
  },
  'required': ['email'],
});
```

---

## 3. Proposed Package Structure (Post-Enhancement)

```
formix/
├── packages/
│   ├── formix_core/           # Core validation engine (sync)
│   ├── formix_async/          # Async validation support
│   ├── formix_form/           # Form schema & state management
│   ├── formix_flutter/        # Flutter adapters & widgets
│   ├── formix_string/         # String rules
│   ├── formix_number/         # Number rules
│   ├── formix_datetime/       # DateTime rules
│   ├── formix_collection/     # List/Map rules
│   ├── formix_file/           # File validation (Flutter)
│   ├── formix_credit_card/    # Payment validation
│   ├── formix_test/           # Testing utilities
│   ├── formix_l10n/           # Pre-built localized messages
│   └── formix_gen/            # Code generation
├── examples/
│   ├── flutter_example/       # Basic Flutter demo
│   ├── async_example/         # Async validation demo
│   └── form_builder_example/  # Advanced form demo
└── docs/
    ├── getting-started.md
    ├── api-reference.md
    └── migration-guide.md
```

---

## 4. Breaking Changes Considerations

### 4.1 Recommended Breaking Changes for v1.0

| Change | Reason | Migration |
|--------|--------|-----------|
| Rename `Formix` to `Validator` | More intuitive naming | Simple find/replace |
| Move `Validate` factory to `Validators` | Consistent with Flutter naming | `Validate.all` → `Validators.all` |
| Add `ValidationContext` parameter | Future-proof API | Optional parameter, backward compatible |
| Standardize error types | Better DX | Use `ValidatorError<E>` wrapper |

### 4.2 Deprecation Strategy

```dart
@Deprecated('Use Validators.all instead. Will be removed in v2.0')
class Validate {
  // Forward to new implementation
}
```

---

## 5. Success Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| Pub.dev likes | 500+ | 6 months post-launch |
| GitHub stars | 300+ | 6 months post-launch |
| Test coverage | 95%+ | CI/CD pipeline |
| Documentation coverage | 100% public API | dartdoc analysis |
| Example coverage | All features demonstrated | Manual review |
| Performance | <1ms for 10-rule validation | Benchmark suite |

---

## 6. Implementation Priority Matrix

```
                    HIGH IMPACT
                        │
    ┌───────────────────┼───────────────────┐
    │                   │                   │
    │   P1: Form State  │   P0: Async       │
    │   Cross-field     │   Validation      │
    │                   │                   │
LOW ├───────────────────┼───────────────────┤ HIGH
EFFORT│                 │                   │ EFFORT
    │   P3: DateTime    │   P2: Context     │
    │   Collection      │   Debouncing      │
    │   Rules           │   Caching         │
    │                   │                   │
    └───────────────────┼───────────────────┘
                        │
                    LOW IMPACT
```

---

## 7. Immediate Action Items

### Week 1-2: Foundation
- [ ] Create `formix_async` package with `AsyncFormix` base class
- [ ] Implement async composition operators (`asyncAll`, `asyncChain`)
- [ ] Add async Flutter integration with debouncing
- [ ] Write comprehensive tests for async validation
- [ ] Update documentation

### Week 3-4: Form Management
- [ ] Create `formix_form` package
- [ ] Implement `FormSchema` and `FormValidationResult`
- [ ] Add cross-field validation support
- [ ] Create `FormixFormBuilder` widget
- [ ] Add form-level example

### Week 5-6: Extended Rules
- [ ] Create `formix_datetime` package
- [ ] Create `formix_collection` package  
- [ ] Create `formix_test` package with matchers
- [ ] Update examples to showcase new packages

---

## 8. Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Breaking changes upset users | Medium | High | Semantic versioning, deprecation warnings |
| Async complexity increases bugs | Medium | Medium | Comprehensive test coverage |
| Scope creep delays releases | High | Medium | Strict phase boundaries, MVP mindset |
| Performance regression | Low | High | Benchmark suite, performance tests |

---

## 9. Appendix: Code Review Notes

### A. Minor Fixes (Can be done immediately)

1. **Fix `MapValue` class** - The mapper result is never used:
```dart
// Current (broken)
class MapValue<TIn, TOut, E> extends Formix<TIn, E> {
  @override
  ValidationResult<TIn, E> validate(TIn value) {
    return validator.validate(value); // mapper never called!
  }
}

// Should be removed or fixed
```

2. **Add `AnyOfCollect` to exports** - Missing from `formix_core.dart`

3. **Add `OptionalNullable` to exports** - Missing from `formix_core.dart`

4. **Improve `_defaultIsEmpty`**:
```dart
bool _defaultIsEmpty<T>(T value) {
  if (value == null) return true;  // Add null check
  if (value is String) return value.isEmpty;
  if (value is Iterable) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}
```

5. **Add `equals` and `hashCode` to composite validators** for testing:
```dart
class AllOf<T, E> extends Formix<T, E> {
  // Add for easier testing
  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is AllOf<T, E> && 
    _listEquals(validators, other.validators);
}
```

---

## Document Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-01-20 | Senior Flutter Dev | Initial review and PRD creation |

---

*This PRD is a living document and should be updated as implementation progresses.*
