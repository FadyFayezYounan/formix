# formix_form

Form-level validation for the Formix ecosystem.

## Features

- Validate entire form models with field selectors
- Field path error reporting (supports nested paths)
- Cross-field rules (mustMatch, mustBeAfter, requiredWhen, etc.)
- Async form validation support

## Quick Example

```dart
import 'package:formix_form/formix_form.dart';
import 'package:formix_core/formix_core.dart';
import 'package:formix_string/formix_string.dart';

class RegistrationForm {
  final String password;
  final String confirmPassword;

  RegistrationForm({required this.password, required this.confirmPassword});
}

final validator = FormValidator<RegistrationForm, String>(
  fields: [
    FieldValidator.path(
      'password',
      selector: (form) => form.password,
      validators: [StringRules.required(error: 'Required')],
    ),
    FieldValidator.path(
      'confirmPassword',
      selector: (form) => form.confirmPassword,
      validators: [
        StringRules.required(error: 'Required').asFieldRule(),
        FieldRules.mustMatch<RegistrationForm, String, String>(
          (form) => form.password,
          error: 'Passwords must match',
        ),
      ],
    ),
  ],
);

final result = validator.validate(
  RegistrationForm(password: 'secret', confirmPassword: 'secret'),
);

if (!result.isValid) {
  print(result.errorsByPath);
}
```
