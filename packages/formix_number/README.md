# formix_number

Numeric validation rules for the Formix ecosystem.
Includes validators for integers, doubles, ranges, and common mathematical properties.

## Installation

```yaml
dependencies:
  formix_number: ^0.1.0
  formix_core: ^0.1.0
```

## Quick Start

```dart
import 'package:formix_number/formix_number.dart';
import 'package:formix_core/formix_core.dart';

final ageValidator = Validate.all<int, String>([
  NumberRules.min(0, error: 'Age cannot be negative'),
  NumberRules.max(150, error: 'Invalid age'),
]);
```

## Examples by Rule Type

### Range Checks

```dart
final temperatureValidator = Validate.all<double, String>([
  NumberRules.range(-10, 50, error: 'Out of range'),
]);
```

### Sign Checks

```dart
final balanceValidator = Validate.all<double, String>([
  NumberRules.nonNegative(error: 'Balance must be >= 0'),
]);
```

### Property Checks

```dart
final batchSizeValidator = Validate.all<int, String>([
  NumberRules.notEquals(0, error: 'Cannot be zero'),
  NumberRules.divisibleBy(4, error: 'Must be divisible by 4'),
]);
```

### Type Specific

```dart
final precisionValidator = Validate.all<double, String>([
  NumberRules.maxDecimalPlaces(3, error: 'Max 3 decimal places'),
]);
```

## Common Use Cases

### Price Validation

```dart
final strictPriceValidator = Validate.all<double, String>([
  NumberRules.positive(error: 'Price must be positive'),
  NumberRules.maxDecimalPlaces(2, error: 'Max 2 decimal places'),
]);
```

### Parsing & Validating Strings

Often you receive a `String` (e.g. from a text field) but need to validate it as a number.
Use `Validate.transform`.

```dart
final stringToAgeValidator = Validate.transform<String, int, String>(
  transform: int.tryParse,
  onNull: 'Please enter a valid number',
  then: ageValidator,
);
```

## Available Rules

### Range Checks

| Rule              | Description                                    |
| ----------------- | ---------------------------------------------- |
| `min(n)`          | Value must be >= n.                            |
| `max(n)`          | Value must be <= n.                            |
| `range(min, max)` | Value must be between min and max (inclusive). |
| `greaterThan(n)`  | Value > n (exclusive).                         |
| `lessThan(n)`     | Value < n (exclusive).                         |

### Sign Checks

| Rule          | Description |
| ------------- | ----------- |
| `positive`    | Value > 0.  |
| `negative`    | Value < 0.  |
| `nonNegative` | Value >= 0. |
| `nonPositive` | Value <= 0. |

### Property Checks

| Rule             | Description     |
| ---------------- | --------------- |
| `equals(n)`      | Value == n.     |
| `notEquals(n)`   | Value != n.     |
| `divisibleBy(n)` | Value % n == 0. |

### Type Specific

| Rule                  | Description                                |
| --------------------- | ------------------------------------------ |
| `isInteger`           | Checks if a double has no fractional part. |
| `even`                | Checks if integer is even.                 |
| `odd`                 | Checks if integer is odd.                  |
| `maxDecimalPlaces(n)` | Validates precision (e.g. currency).       |

## License

MIT
