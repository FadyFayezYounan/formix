# Formix

A generic, extensible Dart validation ecosystem with Flutter integration.
Composable, functional, and type-safe.

## Packages

The ecosystem is split into modular packages so you only import what you need.

| Package                                                 | Description                                            | Version                                                                                                    |
| ------------------------------------------------------- | ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| [**formix_core**](packages/formix_core/README.md)       | Core validation engine, logic, and composition.        | [![pub package](https://img.shields.io/pub/v/formix_core.svg)](https://pub.dev/packages/formix_core)       |
| [**formix_flutter**](packages/formix_flutter/README.md) | Flutter adapters (`FormFieldValidator`, `NullPolicy`). | [![pub package](https://img.shields.io/pub/v/formix_flutter.svg)](https://pub.dev/packages/formix_flutter) |
| [**formix_string**](packages/formix_string/README.md)   | String rules (email, password, regex).                 | [![pub package](https://img.shields.io/pub/v/formix_string.svg)](https://pub.dev/packages/formix_string)   |
| [**formix_number**](packages/formix_number/README.md)   | Number rules (range, precision).                       | [![pub package](https://img.shields.io/pub/v/formix_number.svg)](https://pub.dev/packages/formix_number)   |

## Key Features

- 🎯 **Type-Safe**: Full generic support for input types and custom error types.
- 🧩 **Composable**: Chain validators with `andThen`, `when`, `or`, etc.
- ⚡ **Fail Fast or Collect**: Choose between stopping on the first error or collecting all errors.
- 🛠 **Extensible**: Easily create custom rules by extending the `Rule` class.
- 📱 **Flutter Ready**: Built-in adapters for `TextFormField` and other Flutter form widgets.

## Quick Start

```dart
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

final emailValidator = Validate.all<String, String>([
  StringRules.required(error: 'Required'),
  StringRules.email(error: 'Invalid email'),
]);

final result = emailValidator.validate('test@example.com');
```

## Examples by Package

### formix_core

```dart
import 'package:formix_core/formix_core.dart';

final nonEmpty = PredicateRule<String, String>(
  predicate: (value) => value.trim().isNotEmpty,
  error: 'Cannot be empty',
);

final shortName = Validate.all<String, String>([
  nonEmpty,
  PredicateRule((v) => v.length <= 20, error: 'Too long'),
]);
```

### formix_string

```dart
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

final passwordValidator = Validate.all<String, String>([
  StringRules.minLength(8, error: 'Too short'),
  StringRules.hasUppercase(error: 'Needs uppercase'),
  StringRules.hasDigit(error: 'Needs number'),
]);
```

### formix_number

```dart
import 'package:formix_core/formix_core.dart';
import 'package:formix_number/formix_number.dart';

final priceValidator = Validate.all<double, String>([
  NumberRules.positive(error: 'Must be positive'),
  NumberRules.maxDecimalPlaces(2, error: 'Max 2 decimals'),
]);
```

### formix_flutter

```dart
import 'package:flutter/material.dart';
import 'package:formix_flutter/formix_flutter.dart';
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

final emailValidator = Validate.all<String, String>([
  StringRules.required(error: 'Required'),
  StringRules.email(error: 'Invalid email'),
]);

TextFormField(
  validator: emailValidator.toFieldValidator(),
)
```

### Async Validation (NEW in v0.3.0)

```dart
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

// Username validation with async uniqueness check
final usernameValidator = StringRules.minLength(3, 'Too short')
  .toAsync()  // Convert sync to async
  .andThen(AsyncStringRules.unique(
    checkUnique: (username) async {
      final response = await api.checkUsername(username);
      return response.available;
    },
    error: 'Username already taken',
  ))
  .debounce(Duration(milliseconds: 300))  // Debounce for better UX
  .withTimeout(Duration(seconds: 5), timeoutError: 'Timeout');

final result = await usernameValidator.validate('john');
```

## Documentation
  StringRules.required(error: 'Required'),
  StringRules.email(error: 'Invalid email'),
]);

TextFormField(
  validator: emailValidator.toFieldValidator(
    nullPolicy: NullPolicy.invalid(error: 'Email is required'),
  ),
);
```

## Documentation

- [Architecture Guide](docs/ARCHITECTURE.md) - In-depth architecture, design decisions, and patterns
- [Phase 1 Summary](docs/PHASE1_SUMMARY.md) - Foundation & critical fixes (v0.2.0)
- [Phase 2 Summary](docs/PHASE2_SUMMARY.md) - Async validation support (v0.3.0)
- [API Reference](https://pub.dev/documentation/formix_core/latest/) - Complete API documentation

## Development

This is a monorepo managed by [Melos](https://melos.invertase.dev).

```bash
# Bootstrap local packages
melos bootstrap

# Run tests across all packages
melos run test:all
```

## License

MIT License - see [LICENSE](LICENSE)
