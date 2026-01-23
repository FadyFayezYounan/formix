# Formix

<p align="center">
  <strong>A generic, extensible Dart validation ecosystem with Flutter integration.</strong><br>
  Composable, functional, and type-safe.
</p>

<p align="center">
  <a href="https://pub.dev/packages/formix_core"><img src="https://img.shields.io/pub/v/formix_core.svg" alt="pub package"></a>
  <a href="https://github.com/FadyFayezYounan/formix/actions"><img src="https://github.com/FadyFayezYounan/formix/workflows/CI/badge.svg" alt="CI"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
</p>

---

## Why Formix?

- 🎯 **Type-Safe**: Full generic support for input types AND custom error types (strings, enums, sealed classes)
- 🧩 **Composable**: Chain validators with `andThen`, combine with `all`/`any`, add conditions with `when`
- ⚡ **Performance**: Built-in caching (`cached()`, `lruCached()`) and lazy evaluation
- 🛠 **Extensible**: Create custom rules by extending `Rule` or using `PredicateRule`/`FunctionRule`
- 📱 **Flutter Ready**: Seamless integration with `TextFormField` and Flutter forms
- 🧪 **Testable**: Dedicated testing utilities with matchers and helpers

## Packages

| Package | Description | Pub |
|---------|-------------|-----|
| [**formix_core**](packages/formix_core/) | Core validation engine and composition | [![pub](https://img.shields.io/pub/v/formix_core.svg)](https://pub.dev/packages/formix_core) |
| [**formix_validators**](packages/formix_validators/) | Built-in validators (string, number, date, collections) | [![pub](https://img.shields.io/pub/v/formix_validators.svg)](https://pub.dev/packages/formix_validators) |
| [**formix_flutter**](packages/formix_flutter/) | Flutter integration for form fields | [![pub](https://img.shields.io/pub/v/formix_flutter.svg)](https://pub.dev/packages/formix_flutter) |
| [**formix_test**](packages/formix_test/) | Testing utilities and matchers | [![pub](https://img.shields.io/pub/v/formix_test.svg)](https://pub.dev/packages/formix_test) |

## Quick Start

### Installation

```yaml
dependencies:
  formix_core: ^0.1.0
  formix_validators: ^0.1.0
  formix_flutter: ^0.1.0  # For Flutter projects

dev_dependencies:
  formix_test: ^0.1.0
```

### Basic Usage

```dart
import 'package:formix_core/formix_core.dart';
import 'package:formix_validators/formix_validators.dart';

// Create a validator
final emailValidator = Validate.all<String, String>([
  StringRules.required(error: 'Email is required'),
  StringRules.email(error: 'Invalid email format'),
]);

// Validate
final result = emailValidator.validate('test@example.com');

// Handle result
switch (result) {
  case Valid(:final value):
    print('Valid email: $value');
  case Invalid(:final error):
    print('Error: $error');
  case InvalidAll(:final errors):
    print('Errors: $errors');
}
```

### With Flutter

```dart
import 'package:flutter/material.dart';
import 'package:formix_flutter/formix_flutter.dart';
import 'package:formix_validators/formix_validators.dart';

class EmailField extends StatelessWidget {
  final emailValidator = Validate.all<String, String>([
    StringRules.required(error: 'Email is required'),
    StringRules.email(error: 'Invalid email'),
  ]);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(labelText: 'Email'),
      validator: emailValidator.toFieldValidator(),
    );
  }
}
```

## Core Concepts

### Validators

Everything in Formix is a `Formix<T, E>` where:
- `T` is the input type (e.g., `String`, `int`, `DateTime`)
- `E` is the error type (e.g., `String`, `enum`, sealed class)

### Composition

```dart
// All must pass (fail-fast)
final validator = Validate.all<String, String>([rule1, rule2, rule3]);

// All must pass (collect all errors)
final validator = Validate.allCollect<String, String>([rule1, rule2, rule3]);

// Any one must pass
final validator = Validate.any<String, String>([rule1, rule2], fallbackError: 'None passed');

// Sequential chain
final validator = rule1.andThen(rule2).andThen(rule3);

// Conditional
final validator = rule.when((value) => value.isNotEmpty);
```

### Caching for Performance

```dart
// Single-value cache (ideal for form fields)
final cached = emailValidator.cached();

// LRU cache (ideal for search/autocomplete)
final lruCached = searchValidator.lruCached(maxSize: 20);

// User types: "h" → "he" → "hel" → "hell" → "hel" (backspace)
// LRU cache hits on backspace! No recomputation needed.
```

### Custom Error Types

```dart
// With enums
enum EmailError { required, invalidFormat, tooLong }

final validator = Validate.all<String, EmailError>([
  StringRules.required(error: EmailError.required),
  StringRules.email(error: EmailError.invalidFormat),
  StringRules.maxLength(255, error: EmailError.tooLong),
]);

// With sealed classes (recommended for i18n)
sealed class PasswordError {
  const PasswordError();
}
class PasswordRequired extends PasswordError {}
class PasswordTooShort extends PasswordError {
  final int minLength;
  const PasswordTooShort(this.minLength);
}
```

## Examples

See the [examples](examples/) folder for complete Flutter examples demonstrating:
- Registration form with multiple validators
- Custom error types with i18n-ready patterns
- Real-time validation feedback

## Documentation

- [formix_core README](packages/formix_core/README.md) - Core concepts and API
- [formix_validators README](packages/formix_validators/README.md) - Available validators
- [formix_flutter README](packages/formix_flutter/README.md) - Flutter integration
- [formix_test README](packages/formix_test/README.md) - Testing utilities

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting a PR.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
