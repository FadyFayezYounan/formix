# formix_core

Generic, type-safe validation engine for Dart.
The core logic engine for the Formix validation ecosystem. Provides a type-safe, composable, and functional approach to data validation in Dart.

## Installation

```yaml
dependencies:
  formix_core: ^0.1.0
```

## Features

- **Type-Safe**: Validators are typed for both input `T` and error `E`.
- **Composable**: Build complex logic from simple rules using `all`, `any`, `chain`, etc.
- **Fluent API**: Ergonomic extension methods like `.andThen()`, `.when()`, `.optional()`.
- **Transformation**: Parse and validate in one go (e.g., `String` -> `int`).
- **No Flutter Dependency**: Pure Dart, can be used in server-side Dart or CLI apps.

## Core Concepts

- **Rule**: The atomic unit of validation.
- **Validate**: Static factory entry point for composition.
- **ValidationResult**: `Valid`, `Invalid`, or `InvalidAll`.
- **Formix**: Alias for the base class; `Validate` is the recommended entry point.

## Usage

### Basic Rule (PredicateRule)

A `Rule` is the atomic unit of validation. Use `PredicateRule` for simple checks.

```dart
import 'package:formix_core/formix_core.dart';

final notEmpty = PredicateRule<String, String>(
  predicate: (value) => value.isNotEmpty,
  error: 'Cannot be empty',
);

final result = notEmpty.validate('hello'); // Valid('hello')
```

### Composition Examples

#### Fail Fast (all)

```dart
final emailValidator = Validate.all<String, String>([
  notEmpty,
  PredicateRule(
    predicate: (v) => v.contains('@'),
    error: 'Must contain @',
  ),
]);
```

#### Collect All Errors (allCollect)

```dart
final allErrors = Validate.allCollect<String, String>([
  notEmpty,
  PredicateRule((v) => v.contains('@'), error: 'Missing @'),
  PredicateRule((v) => v.contains('.'), error: 'Missing dot'),
]);

final result = allErrors.validate(''); // InvalidAll([...])
```

#### Alternatives (any)

```dart
final phoneValidator = PredicateRule<String, String>(
  predicate: (v) => v.startsWith('+') && v.length >= 10,
  error: 'Invalid phone',
);

final phoneOrEmail = Validate.any<String, String>([
  emailValidator,
  phoneValidator,
], fallbackError: 'Must be valid email OR phone');
```

#### Sequential (chain)

```dart
final chainValidator = Validate.chain<String, String>([
  notEmpty,
  PredicateRule((v) => v.length >= 3, error: 'Too short'),
  PredicateRule((v) => v.length <= 20, error: 'Too long'),
]);
```

#### Conditional (when)

```dart
final conditional = Validate.when<String, String>(
  test: (v) => v.startsWith('admin_'),
  then: PredicateRule((v) => v.length >= 10, error: 'Admin too short'),
  orElse: PredicateRule((v) => v.length >= 3, error: 'User too short'),
);
```

### Fluent API Extensions

Chain methods for readable flows.

```dart
final validator = Validate.all<String, String>([rule1, rule2])
    .andThen(rule3)                   // Run rule3 only if previous pass
    .when((v) => v.length > 5)        // Conditional validation
    .mapError((e) => e.toUpperCase()) // Transform errors
    .optional();                      // Skip if empty
```

### Transformation

Validate and transform types simultaneously.

```dart
final portValidator = Validate.transform<String, int, String>(
  transform: int.tryParse,
  onNull: 'Must be a number',
  then: Validate.all([
    PredicateRule((n) => n > 0, error: 'Must be positive'),
    PredicateRule((n) => n <= 65535, error: 'Invalid port'),
  ]),
);
```

### Optional Values

```dart
final optionalTag = Validate.all<String, String>([
  PredicateRule((v) => v.length <= 10, error: 'Too long'),
]).optional();
```

### Validation Result

The `validate` method returns a sealed union `ValidationResult<T, E>`.

```dart
switch (result) {
  case Valid(:final value):
    print('Success: $value');

  case Invalid(:final error):
    print('Error: $error');

  case InvalidAll(:final errors):
    print('Errors: ${errors.join(', ')}');
}
```

## Custom Rules

Extend `Rule` to create reusable business logic.

```dart
class StrongPassword extends Rule<String, String> {
  @override
  ValidationResult<String, String> validate(String value) {
    if (value.length < 8) return Invalid('Too short');
    if (!value.contains(RegExp(r'[A-Z]'))) return Invalid('Needs uppercase');
    return Valid(value);
  }
}
```

## License

MIT
