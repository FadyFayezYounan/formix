import 'package:flutter_test/flutter_test.dart';
import 'package:formix_flutter/formix_flutter.dart';

void main() {
  group('FieldController', () {
    test('initializes with initial value', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'test@test.com',
      );

      expect(controller.value, 'test@test.com');
      expect(controller.initialValue, 'test@test.com');
      expect(controller.dirty, false);
    });

    test('tracks dirty state when value changes', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'test@test.com',
      );

      expect(controller.dirty, false);

      controller.updateValue('new@test.com');
      expect(controller.dirty, true);
      expect(controller.value, 'new@test.com');

      controller.updateValue('test@test.com');
      expect(controller.dirty, false);
    });

    test('validates value correctly', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty && value.contains('@'),
          error: 'Invalid email',
        ),
      );

      controller.updateValue('test@test.com');
      final result1 = controller.validate();
      expect(result1, isA<Valid<String, String>>());
      expect(controller.isValid, true);
      expect(controller.hasErrors, false);

      controller.updateValue('invalid');
      final result2 = controller.validate();
      expect(result2, isA<Invalid<String, String>>());
      expect(controller.isValid, false);
      expect(controller.hasErrors, true);
      expect(controller.firstError, 'Invalid email');
    });

    test('tracks touched state', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      expect(controller.touched, false);

      controller.markTouched();
      expect(controller.touched, true);

      controller.markUntouched();
      expect(controller.touched, false);
    });

    test('resets to initial state', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'initial@test.com',
      );

      controller.updateValue('changed@test.com');
      controller.markTouched();
      controller.validate();

      expect(controller.value, 'changed@test.com');
      expect(controller.touched, true);
      expect(controller.validated, true);

      controller.reset();

      expect(controller.value, 'initial@test.com');
      expect(controller.touched, false);
      expect(controller.validated, false);
      expect(controller.dirty, false);
    });

    test('clears errors without resetting value', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.contains('@'),
          error: 'Invalid email',
        ),
      );

      controller.updateValue('invalid');
      controller.validate();
      expect(controller.hasErrors, true);

      controller.clearErrors();
      expect(controller.hasErrors, false);
      expect(controller.value, 'invalid'); // Value should remain
    });

    test('notifies listeners on value change', () {
      final controller = FieldController<String, String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      var notified = false;
      controller.addListener(() {
        notified = true;
      });

      controller.updateValue('test@test.com');
      expect(notified, true);
    });
  });

  group('FormixController', () {
    test('registers and unregisters fields', () {
      final controller = FormixController<String>();

      final emailField = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.contains('@'),
          error: 'Invalid email',
        ),
        initialValue: 'test@test.com',
      );

      expect(controller.fields.length, 1);
      expect(controller.fields['email'], emailField);

      controller.unregisterField('email');
      expect(controller.fields.length, 0);
    });

    test('throws error when registering duplicate field', () {
      final controller = FormixController<String>();

      controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.contains('@'),
          error: 'Invalid email',
        ),
      );

      expect(
        () => controller.registerField<String>(
          name: 'email',
          validator: PredicateRule<String, String>(
            predicate: (value) => value.isNotEmpty,
            error: 'Required',
          ),
        ),
        throwsStateError,
      );
    });

    test('validates all fields', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.contains('@'),
          error: 'Invalid email',
        ),
      );

      final password = controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.length >= 8,
          error: 'Password too short',
        ),
      );

      email.updateValue('test@test.com');
      password.updateValue('password123');

      final result = controller.validateAll();
      expect(result.isValid, true);
      expect(result.errors, isEmpty);
    });

    test('collects errors from all invalid fields', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.contains('@'),
          error: 'Invalid email',
        ),
      );

      final password = controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.length >= 8,
          error: 'Password too short',
        ),
      );

      email.updateValue('invalid');
      password.updateValue('short');

      final result = controller.validateAll();
      expect(result.isValid, false);
      expect(result.errors.length, 2);
      expect(result.errors['email'], ['Invalid email']);
      expect(result.errors['password'], ['Password too short']);
    });

    test('tracks touched state across all fields', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      final password = controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      expect(controller.touched, false);

      email.markTouched();
      expect(controller.touched, true);

      email.markUntouched();
      password.markTouched();
      expect(controller.touched, true);
    });

    test('tracks dirty state across all fields', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: '',
      );

      expect(controller.dirty, false);

      email.updateValue('test@test.com');
      expect(controller.dirty, true);

      email.reset();
      expect(controller.dirty, false);
    });

    test('marks all fields as touched', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      final password = controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      expect(email.touched, false);
      expect(password.touched, false);

      controller.markAllTouched();

      expect(email.touched, true);
      expect(password.touched, true);
    });

    test('resets all fields', () {
      final controller = FormixController<String>();

      final email = controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'test@test.com',
      );

      final password = controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'password',
      );

      email.updateValue('new@test.com');
      password.updateValue('newpassword');
      email.markTouched();
      password.markTouched();

      controller.reset();

      expect(email.value, 'test@test.com');
      expect(password.value, 'password');
      expect(email.touched, false);
      expect(password.touched, false);
    });

    test('gets current values of all fields', () {
      final controller = FormixController<String>();

      controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'test@test.com',
      );

      controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'password123',
      );

      final values = controller.values;
      expect(values['email'], 'test@test.com');
      expect(values['password'], 'password123');
    });

    test('applies form-level rules', () {
      final controller = FormixController<String>();

      controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => true, // Always valid individually
          error: '',
        ),
        initialValue: '',
      );

      controller.registerField<String>(
        name: 'phone',
        validator: PredicateRule<String, String>(
          predicate: (value) => true, // Always valid individually
          error: '',
        ),
        initialValue: '',
      );

      controller.addFormRule(
        FormRules.atLeastOne<String>(
          ['email', 'phone'],
          'Provide at least one contact method',
        ),
      );

      final result = controller.validateAll();
      expect(result.isValid, false);
      expect(result.errors['email'], ['Provide at least one contact method']);
      expect(result.errors['phone'], ['Provide at least one contact method']);
    });

    test('applies cross-field validators', () {
      final controller = FormixController<String>();

      controller.registerField<String>(
        name: 'password',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.length >= 8,
          error: 'Too short',
        ),
        initialValue: 'password123',
      );

      controller.registerField<String>(
        name: 'confirmPassword',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
        initialValue: 'different',
      );

      controller.addCrossFieldValidator<String>(
        fieldName: 'confirmPassword',
        validator: CrossFieldValidator<String, String>(
          validator: (value, context) {
            final password = context['password'] as String?;
            if (password != null && value != password) {
              return Invalid('Passwords must match');
            }
            return Valid(value);
          },
        ),
      );

      final result = controller.validateAll();
      expect(result.isValid, false);
      expect(result.errors['confirmPassword'], contains('Passwords must match'));
    });

    test('gets field by name', () {
      final controller = FormixController<String>();

      controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      final field = controller.getField<String>('email');
      expect(field, isNotNull);
      expect(field!.name, 'email');

      final nonexistent = controller.getField<String>('nonexistent');
      expect(nonexistent, isNull);
    });

    test('notifies listeners on changes', () {
      final controller = FormixController<String>();
      var notified = false;

      controller.addListener(() {
        notified = true;
      });

      controller.registerField<String>(
        name: 'email',
        validator: PredicateRule<String, String>(
          predicate: (value) => value.isNotEmpty,
          error: 'Required',
        ),
      );

      expect(notified, true);
    });
  });

  group('FormValidationResult', () {
    test('creates valid result', () {
      final result = FormValidationResult<String>.valid({
        'email': 'test@test.com',
        'password': 'password123',
      });

      expect(result.isValid, true);
      expect(result.errors, isEmpty);
      expect(result.values['email'], 'test@test.com');
    });

    test('creates invalid result', () {
      final result = FormValidationResult<String>.invalid(
        {
          'email': ['Invalid email'],
          'password': ['Too short', 'Needs uppercase'],
        },
        {
          'email': 'invalid',
          'password': 'pass',
        },
      );

      expect(result.isValid, false);
      expect(result.errors.length, 2);
      expect(result.hasErrorsFor('email'), true);
      expect(result.hasErrorsFor('password'), true);
    });

    test('gets errors for specific field', () {
      final result = FormValidationResult<String>.invalid(
        {
          'email': ['Invalid email'],
          'password': ['Too short'],
        },
        {},
      );

      expect(result.errorsFor('email'), ['Invalid email']);
      expect(result.errorsFor('password'), ['Too short']);
      expect(result.errorsFor('nonexistent'), isEmpty);
    });

    test('gets first error for field', () {
      final result = FormValidationResult<String>.invalid(
        {
          'password': ['Too short', 'Needs uppercase'],
        },
        {},
      );

      expect(result.firstErrorFor('password'), 'Too short');
      expect(result.firstErrorFor('nonexistent'), isNull);
    });
  });
}
