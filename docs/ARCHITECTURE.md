# Formix Architecture

## Overview

Formix is a type-safe, functional validation framework for Dart and Flutter applications. It follows a pure functional, immutable design pattern with strong type safety through Dart 3.0+ sealed classes and generics.

## Core Principles

### 1. Pure Functional Design
- All validators are **immutable**
- Validation functions are **side-effect free**
- Results are **value objects** (sealed classes)
- Enables **predictable testing** and **composition**

### 2. Type Safety
- Generic over both **value type** (`T`) and **error type** (`E`)
- Sealed classes ensure **exhaustive pattern matching**
- No runtime type errors in validation logic

### 3. Composability
- Small, focused validators combine to form complex rules
- Multiple composition patterns (AllOf, AnyOf, Chain, etc.)
- Fluent API through extension methods

### 4. Zero Dependencies
- Core package has no external dependencies
- Optional packages add domain-specific rules (string, number)
- Flutter integration is a separate package

---

## Package Structure

```
formix/
├── packages/
│   ├── formix_core/          # Core validation engine
│   │   ├── src/
│   │   │   ├── formix.dart            # Base abstraction
│   │   │   ├── validation_result.dart  # Result types
│   │   │   ├── rule.dart               # Rule abstractions
│   │   │   ├── extensions.dart         # Fluent API
│   │   │   └── composite/              # Composition patterns
│   │   │       ├── all_of.dart         # AND logic
│   │   │       ├── any_of.dart         # OR logic
│   │   │       ├── chain.dart          # Sequential validation
│   │   │       ├── conditional.dart    # Conditional logic
│   │   │       ├── optional.dart       # Optional validation
│   │   │       └── transform.dart      # Value transformation
│   │   └── test/
│   │
│   ├── formix_string/         # String validation rules
│   │   ├── src/
│   │   │   └── string_rules.dart
│   │   └── test/
│   │
│   ├── formix_number/         # Number validation rules
│   │   ├── src/
│   │   │   └── number_rules.dart
│   │   └── test/
│   │
│   └── formix_flutter/        # Flutter integration
│       ├── src/
│       │   ├── field_validator.dart
│       │   └── null_policy.dart
│       └── test/
│
└── examples/
    └── flutter_example/
```

### Package Responsibilities

| Package | Responsibility | Dependencies |
|---------|---------------|--------------|
| `formix_core` | Core validation engine, result types, composition | None |
| `formix_string` | String-specific validation rules | `formix_core` |
| `formix_number` | Number-specific validation rules | `formix_core` |
| `formix_flutter` | Flutter widget integration | `formix_core`, `flutter` |

---

## Core Architecture

### Data Flow

```
Input Value (T)
      ↓
   Formix<T, E>
      ↓
   validate(value)
      ↓
ValidationResult<T, E>
      ├─→ Valid(T)
      ├─→ Invalid(E)
      └─→ InvalidAll(List<E>)
```

### Type Hierarchy

```
Formix<T, E>
  ├─→ Rule<T, E>
  │    ├─→ PredicateRule<T, E>
  │    └─→ FunctionRule<T, E>
  │
  └─→ Composite Validators
       ├─→ AllOf<T, E>
       ├─→ AllOfCollect<T, E>
       ├─→ AnyOf<T, E>
       ├─→ AnyOfCollect<T, E>
       ├─→ Chain<TIn, TOut, E>
       ├─→ When<T, E>
       ├─→ Optional<T, E>
       ├─→ Transform<TIn, TOut, E>
       ├─→ MapError<T, EIn, EOut>
       ├─→ Recover<T, E>
       └─→ Tap<T, E>
```

---

## Key Components

### 1. ValidationResult (Sealed Class)

Represents the outcome of validation. Sealed class ensures exhaustive handling.

```dart
sealed class ValidationResult<T, E> {
  const ValidationResult();
  
  bool get isValid;
  bool get isInvalid;
  T? get valueOrNull;
  E? get errorOrNull;
  List<E> get errors;
}

final class Valid<T, E> extends ValidationResult<T, E> {
  const Valid(this.value);
  final T value;
}

final class Invalid<T, E> extends ValidationResult<T, E> {
  const Invalid(this.error);
  final E error;
}

final class InvalidAll<T, E> extends ValidationResult<T, E> {
  const InvalidAll(this.errors);
  final List<E> errors;
}
```

**Design Rationale:**
- Sealed class forces exhaustive pattern matching
- Three distinct states: single success, single error, multiple errors
- Immutable for thread safety and predictability

### 2. Formix (Base Abstraction)

The core validator interface. All validators implement this.

```dart
abstract class Formix<T, E> {
  const Formix();
  
  ValidationResult<T, E> validate(T value);
}
```

**Design Rationale:**
- Simple contract: input → result
- Generic over both value and error types
- No side effects, pure function

### 3. Rule Implementations

#### PredicateRule
Simple boolean predicate-based validation.

```dart
class PredicateRule<T, E> extends Rule<T, E> {
  final bool Function(T value) predicate;
  final E error;
}
```

**Use Case:** Simple pass/fail validation (e.g., `value.isNotEmpty`)

#### FunctionRule
Custom validation logic returning a result.

```dart
class FunctionRule<T, E> extends Rule<T, E> {
  final ValidationResult<T, E> Function(T value) validator;
}
```

**Use Case:** Complex validation requiring multiple checks or custom error selection

### 4. Composition Patterns

#### AllOf (AND Logic)
All validators must pass. Fails fast by default.

```dart
final validator = AllOf<String, String>([
  notEmptyRule,
  minLengthRule,
  emailRule,
]);
```

**Variants:**
- `AllOf` - Fail fast (returns first error)
- `AllOfCollect` - Collects all errors

#### AnyOf (OR Logic)
At least one validator must pass.

```dart
final validator = AnyOf<String, String>([
  emailRule,
  phoneRule,
], fallbackError: 'Invalid contact');
```

**Variants:**
- `AnyOf` - Returns last error or fallback
- `AnyOfCollect` - Collects all errors if all fail

#### Chain (Sequential)
Validates sequentially, passing value through transformations.

```dart
final validator = Chain<String, int, String>([
  parseIntRule,
  positiveRule,
  lessThanHundredRule,
]);
```

**Use Case:** Multi-step validation pipeline

#### Transform
Transforms input type before validation.

```dart
final validator = Transform<String, int, String>(
  transform: int.tryParse,
  onNull: 'Not a number',
  then: positiveIntRule,
);
```

**Use Case:** Parsing strings to typed values (int, DateTime, etc.)

#### Conditional (When)
Validates only when condition is met.

```dart
final validator = When<String, String>(
  condition: (v) => v.isNotEmpty,
  validator: emailRule,
);
```

**Use Case:** Context-dependent validation

#### Optional
Skips validation for empty values.

```dart
final validator = Optional<String, String>(
  validator: emailRule,
  isEmpty: (v) => v.isEmpty,
);
```

**Use Case:** Optional form fields

#### MapError
Transforms error types.

```dart
final validator = MapError<String, AppError, String>(
  validator: emailValidator,
  mapper: (error) => error.toString(),
);
```

**Use Case:** Converting between error representations

#### Recover
Provides default value on validation failure.

```dart
final validator = Recover<int, String>(
  validator: ageValidator,
  onError: (errors) => 0,
);
```

**Use Case:** Graceful degradation with defaults

#### Tap
Side effects without affecting validation.

```dart
final validator = Tap<String, String>(
  validator: emailRule,
  onValid: (v) => log('Valid: $v'),
  onInvalid: (errors) => log('Errors: $errors'),
);
```

**Use Case:** Logging, analytics, debugging

---

## Extension Points

### 1. Custom Rules

Create domain-specific rules by extending `Rule`:

```dart
class EmailRule extends Rule<String, String> {
  const EmailRule();
  
  @override
  ValidationResult<String, String> validate(String value) {
    if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return Valid(value);
    }
    return Invalid('Invalid email');
  }
}
```

### 2. Custom Composites

Create reusable composite patterns:

```dart
class PasswordValidator extends Formix<String, String> {
  const PasswordValidator();
  
  @override
  ValidationResult<String, String> validate(String value) {
    return AllOf<String, String>([
      StringRules.minLength(8, error: 'Too short'),
      StringRules.hasUppercase(error: 'Need uppercase'),
      StringRules.hasDigit(error: 'Need digit'),
      StringRules.hasSpecialChar(error: 'Need special char'),
    ]).validate(value);
  }
}
```

### 3. Factory Methods

Add domain-specific factory methods:

```dart
abstract final class UserRules {
  static Rule<String, String> username() => Formix.all([
    StringRules.required(error: 'Username required'),
    StringRules.minLength(3, error: 'Too short'),
    StringRules.alphanumeric(error: 'Alphanumeric only'),
  ]);
}
```

---

## Flutter Integration

### FieldValidator

Bridges Formix validators to Flutter's `TextFormField`:

```dart
extension FormixFlutterExtension<E> on Formix<String, E> {
  FieldValidator<E> toFieldValidator({
    String Function(E error)? formatter,
    NullPolicy nullPolicy = NullPolicy.treatAsEmpty,
  });
}
```

**Usage:**
```dart
TextFormField(
  validator: emailValidator.toFieldValidator(
    formatter: (error) => error.toString(),
  ),
)
```

### NullPolicy

Defines how `null` inputs are handled:
- `treatAsEmpty` - Treat null as empty string
- `alwaysValid` - Skip validation for null
- `alwaysInvalid` - Return error for null

---

## Design Decisions

### Why Sealed Classes?

Ensures exhaustive pattern matching and compile-time safety:

```dart
switch (result) {
  case Valid(:final value):
    // Handle valid
  case Invalid(:final error):
    // Handle single error
  case InvalidAll(:final errors):
    // Handle multiple errors
}
// Compiler ensures all cases are covered
```

### Why Generic Error Types?

Allows type-safe error handling:

```dart
// String errors
Formix<String, String>

// Enum errors
enum ValidationError { empty, tooShort, invalid }
Formix<String, ValidationError>

// Custom error classes
sealed class EmailError { ... }
Formix<String, EmailError>
```

### Why Immutable?

- **Predictability**: Same input always produces same output
- **Thread Safety**: Safe to share across isolates
- **Testability**: No hidden state to manage
- **Caching**: Results can be memoized safely

### Why No Async in Core?

Phase 1 focuses on synchronous validation for:
- **Simplicity**: Easier to reason about
- **Performance**: No async overhead for common cases
- **Composition**: Sync validators compose cleanly

Async validation comes in Phase 2 with dedicated types.

---

## Testing Strategy

### Unit Tests
- Each validator tested in isolation
- Edge cases (empty, null, boundary values)
- Error message accuracy

### Composition Tests
- Nested validators
- Complex chains
- Error propagation

### Integration Tests (Flutter)
- Field validator integration
- Form state management
- User interaction flows

---

## Performance Considerations

### Validation Cost
- **Predicates**: O(1) - Simple boolean check
- **Regex**: O(n) - Linear in string length
- **AllOf**: O(k) - k = number of validators (fail-fast)
- **Chain**: O(k) - Sequential execution

### Memory
- **Validators**: Zero allocation (const constructors)
- **Results**: Small sealed classes (value + metadata)
- **Errors**: Only allocated on failure

### Optimization Tips
1. Use `AllOf` (fail-fast) for independent checks
2. Order rules from cheapest to most expensive
3. Use `Chain` only when order matters
4. Reuse validator instances (they're immutable)

---

## Future Enhancements (Phase 2+)

### Async Validation
```dart
abstract class AsyncFormix<T, E> {
  Future<ValidationResult<T, E>> validate(T value);
}
```

### Form-Level State
```dart
class FormixController<E> extends ChangeNotifier {
  void registerField<T>(String name, Formix<T, E> validator);
  Future<FormValidationResult<E>> validateAll();
}
```

### Cross-Field Validation
```dart
class CrossFieldValidator<E> extends Formix<Map<String, dynamic>, E> {
  // Validate field A based on field B
}
```

---

## Migration Guide

### From 0.1.x to 0.2.x

**Breaking Changes:**
- `MapValue` class removed (use `Transform` instead)

**Migration:**
```dart
// Old (0.1.x) - MapValue didn't actually transform
final old = MapValue<String, String, String>(
  validator: trimRule,
  mapper: (value) => value.toLowerCase(),
);

// New (0.2.x) - Use Transform for actual transformation
final new = Transform<String, String, String>(
  transform: (value) => value.toLowerCase(),
  onNull: 'Invalid', // Required
  then: trimRule,
);

// Or just compose validators directly
final composed = trimRule.andThen(lowercaseRule);
```

**New Features:**
- `emailStrict()` - RFC 5322 compliant email validation
- `urlWithScheme()` - URL validation with custom schemes
- `urlRelative()` - Relative URL validation
- `hasSpecialCharCustom()` - Custom special character patterns
- Extended special character set in `hasSpecialChar()`

---

## Contributing

When adding new validators or composites:

1. **Keep it pure**: No side effects in `validate()`
2. **Document thoroughly**: Include usage examples
3. **Test exhaustively**: Unit tests + edge cases
4. **Maintain immutability**: Use `const` constructors
5. **Follow naming**: `verb` for rules, `noun` for composites
6. **Generic errors**: Support any error type `E`

---

## References

- [Dart Language Guide](https://dart.dev/guides)
- [Sealed Classes (Dart 3.0)](https://dart.dev/language/class-modifiers)
- [Pattern Matching](https://dart.dev/language/patterns)
- [RFC 5322 (Email)](https://www.rfc-editor.org/rfc/rfc5322)
- [Functional Programming in Dart](https://dart.dev/guides/language/effective-dart)
