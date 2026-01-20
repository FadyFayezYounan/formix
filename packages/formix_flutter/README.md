# formix_flutter

Flutter integration for the Formix validation ecosystem.
Seamlessly use Formix validators with Flutter's `TextFormField` and `Form` widgets.

## Installation

```yaml
dependencies:
  formix_flutter: ^0.1.0
  formix_core: ^0.1.0
```

## Features

- **Seamless Integration**: Convert any `Formix` validator to a Flutter `FormFieldValidator` with `.toFieldValidator()`.
- **Null Safety**: Configurable `NullPolicy` to handle `null` values from Flutter forms.
- **Context Aware**: Easily map validation errors to localized strings or user-friendly messages.

## Usage

### Simple Field Example

```dart
import 'package:flutter/material.dart';
import 'package:formix_flutter/formix_flutter.dart';
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

class EmailField extends StatelessWidget {
  static final _validator = Validate.all<String, String>([
    StringRules.required(error: 'Email is required'),
    StringRules.email(error: 'Invalid email address'),
  ]);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(labelText: 'Email'),
      validator: _validator.toFieldValidator(),
    );
  }
}
```

### Complete Form Example

Use a `GlobalKey<FormState>` as usual. Formix plays nicely with standard Flutter forms.

```dart
class LoginForm extends StatefulWidget {
  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  final _emailValidator = Validate.all<String, String>([
    StringRules.required(error: 'Required'),
    StringRules.email(error: 'Invalid email'),
  ]);

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            decoration: InputDecoration(labelText: 'Email'),
            validator: _emailValidator.toFieldValidator(),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Processing Data')),
                );
              }
            },
            child: Text('Submit'),
          ),
        ],
      ),
    );
  }
}
```

### Custom Error Types & Localization

If you use enum errors (recommended for i18n), use the `formatter` callback in `toFieldValidator`.

```dart
enum AuthError { empty, invalidEmail }

final validator = Validate.all<String, AuthError>([
  // ... rules returning AuthError
]);

TextFormField(
  validator: validator.toFieldValidator(
    formatter: (error) {
      return switch (error) {
        AuthError.empty => context.l10n.emailEmpty,
        AuthError.invalidEmail => context.l10n.emailInvalid,
      };
    },
  ),
);
```

### Null Policies

Flutter's `validator` receives `String?`. Formix validators typically expect non-nullable input (like `String`).
`NullPolicy` handles the bridge.

| Policy                   | Usage                                   | Description                                                                   |
| ------------------------ | --------------------------------------- | ----------------------------------------------------------------------------- |
| `treatAsEmpty` (Default) | `NullPolicy.treatAsEmpty()`             | Treats `null` as `""`. Ideal for required fields.                            |
| `pass`                   | `NullPolicy.pass()`                     | Passes `null` to the validator. Use if your validator accepts nullable types. |
| `invalid`                | `NullPolicy.invalid(error: ...)`        | Immediately fail if value is null.                                            |
| `transform`              | `NullPolicy.transform(() => 'default')` | Convert null to a specific value before validation.                           |

#### Examples for Each Policy

```dart
final requiredEmail = Validate.all<String, String>([
  StringRules.required(error: 'Required'),
  StringRules.email(error: 'Invalid email'),
]);

TextFormField(
  validator: requiredEmail.toFieldValidator(
    nullPolicy: NullPolicy.treatAsEmpty(),
  ),
);

TextFormField(
  validator: requiredEmail.toFieldValidator(
    nullPolicy: NullPolicy.invalid(error: 'Email is required'),
  ),
);

final optionalNote = Validate.all<String?, String>([
  PredicateRule((v) => v == null || v.length <= 100, error: 'Too long'),
]);

TextFormField(
  validator: optionalNote.toFieldValidator(
    nullPolicy: NullPolicy.pass(),
  ),
);

TextFormField(
  validator: requiredEmail.toFieldValidator(
    nullPolicy: NullPolicy.transform(() => 'noreply@example.com'),
  ),
);
```

#### Example: Optional Field

For optional fields that are valid if empty or null:

```dart
final optionalTagline = Validate.all<String, String>([
  StringRules.maxLength(100, error: 'Too long'),
]).optional();

TextFormField(
  validator: optionalTagline.toFieldValidator(),
);
```

## License

MIT
