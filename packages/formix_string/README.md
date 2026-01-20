# formix_string

String validation rules for the Formix ecosystem.
Essential validators for text input, including common patterns like email, URL, and robust password policies.

## Installation

```yaml
dependencies:
  formix_string: ^0.1.0
  formix_core: ^0.1.0
```

## Quick Start

```dart
import 'package:formix_string/formix_string.dart';
import 'package:formix_core/formix_core.dart';

final emailValidator = Validate.all<String, String>([
  StringRules.required(error: 'Email is required'),
  StringRules.email(error: 'Invalid email format'),
]);
```

## Available Rules

### Content & Length

| Rule                    | Description                                         |
| ----------------------- | --------------------------------------------------- |
| `required`              | Fails if string is empty.                           |
| `trimmedNotEmpty`       | Fails if string is empty after trimming whitespace. |
| `minLength(n)`          | Must have at least n characters.                    |
| `maxLength(n)`          | Must have at most n characters.                     |
| `lengthRange(min, max)` | Length must be within [min, max].                   |

### Format & Patterns

| Rule             | Description                                  |
| ---------------- | -------------------------------------------- |
| `email`          | Validates email format (using simple regex). |
| `url`            | Validates URL format.                        |
| `matches(regex)` | Validates against a custom RegExp.           |
| `digits`         | Only contains numeric digits.                |
| `alpha`          | Only contains letters (a-z, A-Z).            |
| `alphanumeric`   | Only contains letters and digits.            |

### Substring Checks

| Rule                  | Description             |
| --------------------- | ----------------------- |
| `startsWith(prefix)`  | Must start with prefix. |
| `endsWith(suffix)`    | Must end with suffix.   |
| `contains(substring)` | Must contain substring. |

### Character Characteristics

| Rule             | Description                                  |
| ---------------- | -------------------------------------------- |
| `hasUppercase`   | Must contain at least one uppercase letter.  |
| `hasLowercase`   | Must contain at least one lowercase letter.  |
| `hasDigit`       | Must contain at least one digit.             |
| `hasSpecialChar` | Must contain at least one special character. |

## Examples by Rule Type

### Content & Length

```dart
final displayNameValidator = Validate.all<String, String>([
  StringRules.trimmedNotEmpty(error: 'Display name required'),
  StringRules.lengthRange(3, 30, error: 'Must be 3-30 characters'),
]);
```

### Format & Patterns

```dart
final slugValidator = Validate.all<String, String>([
  StringRules.matches(RegExp(r'^[a-z0-9-]+$'), error: 'Invalid slug'),
  StringRules.minLength(3, error: 'Too short'),
]);
```

### Substring Checks

```dart
final supportEmailValidator = Validate.all<String, String>([
  StringRules.endsWith('@example.com', error: 'Must be a company email'),
  StringRules.contains('+', error: 'Use an alias with +'),
]);
```

### Character Characteristics

```dart
final passwordHintsValidator = Validate.all<String, String>([
  StringRules.hasUppercase(error: 'Add an uppercase letter'),
  StringRules.hasDigit(error: 'Add a number'),
  StringRules.hasSpecialChar(error: 'Add a special character'),
]);
```

## Recipes

### Strong Password

Create a robust password policy by composing multiple rules.

```dart
final passwordValidator = Validate.all<String, String>([
  StringRules.minLength(8, error: 'Password too short (min 8 chars)'),
  StringRules.hasUppercase(error: 'Must contain an uppercase letter'),
  StringRules.hasLowercase(error: 'Must contain a lowercase letter'),
  StringRules.hasDigit(error: 'Must contain a number'),
  StringRules.hasSpecialChar(error: 'Must contain a special character'),
]);
```

### Username Policy

```dart
final usernameValidator = Validate.all<String, String>([
  StringRules.lengthRange(3, 20, error: 'Must be between 3-20 chars'),
  StringRules.alphanumeric(error: 'Only letters and numbers allowed'),
]);
```

## License

MIT
