# formix_async

Async validation support for the Formix ecosystem.

## Features

- Async validation base types
- Cancellation tokens
- Debounce and throttle wrappers
- Request deduplication
- Timeout wrapper

## Quick Example

```dart
import 'package:formix_async/formix_async.dart';
import 'package:formix_core/formix_core.dart';

final validator = AsyncFunctionRule<String, String>(
  validator: (value, token) async {
    token?.throwIfCancelled();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return value.isEmpty ? const Invalid('Required') : Valid(value);
  },
).debounce(const Duration(milliseconds: 300));

final result = await validator.validateAsync('hello');
```
