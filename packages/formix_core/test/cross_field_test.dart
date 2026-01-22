import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('CrossFieldValidator', () {
    test('validates with context from other fields', () {
      final validator = CrossFieldValidator<String, String>(
        validator: (value, context) {
          final password = context['password'] as String?;
          if (password != null && value != password) {
            return Invalid('Passwords do not match');
          }
          return Valid(value);
        },
      );

      // When context matches
      final result1 = validator.validateWithContext(
        'password123',
        {'password': 'password123'},
      );
      expect(result1, isA<Valid<String, String>>());

      // When context doesn't match
      final result2 = validator.validateWithContext(
        'password456',
        {'password': 'password123'},
      );
      expect(result2, isA<Invalid<String, String>>());
      expect((result2 as Invalid).error, 'Passwords do not match');
    });

    test('works standalone without context', () {
      final validator = CrossFieldValidator<String, String>(
        validator: (value, context) {
          if (value.length < 3) {
            return Invalid('Too short');
          }
          return Valid(value);
        },
      );

      final result = validator.validate('ab');
      expect(result, isA<Invalid<String, String>>());
    });

    test('can access multiple fields from context', () {
      final validator = CrossFieldValidator<DateTime, String>(
        validator: (endDate, context) {
          final startDate = context['startDate'] as DateTime?;
          if (startDate != null && endDate.isBefore(startDate)) {
            return Invalid('End date must be after start date');
          }
          return Valid(endDate);
        },
      );

      final start = DateTime(2024, 1, 1);
      final end = DateTime(2024, 1, 10);

      final result1 = validator.validateWithContext(end, {'startDate': start});
      expect(result1, isA<Valid<DateTime, String>>());

      final result2 = validator.validateWithContext(start, {'startDate': end});
      expect(result2, isA<Invalid<DateTime, String>>());
    });
  });

  group('FormRule', () {
    test('validates entire form state', () {
      final rule = FormRule<String>(
        validator: (values) {
          final hasEmail = values['email']?.toString().isNotEmpty ?? false;
          final hasPhone = values['phone']?.toString().isNotEmpty ?? false;

          if (!hasEmail && !hasPhone) {
            return {'email': 'Provide at least one contact method'};
          }
          return null;
        },
      );

      // Valid when email provided
      final result1 = rule.validate({'email': 'test@test.com', 'phone': ''});
      expect(result1, isNull);

      // Valid when phone provided
      final result2 = rule.validate({'email': '', 'phone': '1234567890'});
      expect(result2, isNull);

      // Invalid when neither provided
      final result3 = rule.validate({'email': '', 'phone': ''});
      expect(result3, isNotNull);
      expect(result3!['email'], 'Provide at least one contact method');
    });

    test('can return errors for multiple fields', () {
      final rule = FormRule<String>(
        validator: (values) {
          final password = values['password'] as String?;
          final confirm = values['confirmPassword'] as String?;

          if (password != null && confirm != null && password != confirm) {
            return {
              'password': 'Passwords must match',
              'confirmPassword': 'Passwords must match',
            };
          }
          return null;
        },
      );

      final result = rule.validate({
        'password': 'pass123',
        'confirmPassword': 'pass456',
      });

      expect(result, isNotNull);
      expect(result!['password'], 'Passwords must match');
      expect(result['confirmPassword'], 'Passwords must match');
    });
  });

  group('FormRules.atLeastOne', () {
    test('passes when at least one field has a value', () {
      final rule = FormRules.atLeastOne<String>(
        ['email', 'phone'],
        'Provide at least one contact method',
      );

      final result1 = rule.validate({'email': 'test@test.com', 'phone': ''});
      expect(result1, isNull);

      final result2 = rule.validate({'email': '', 'phone': '1234567890'});
      expect(result2, isNull);

      final result3 =
          rule.validate({'email': 'test@test.com', 'phone': '1234567890'});
      expect(result3, isNull);
    });

    test('fails when all fields are empty', () {
      final rule = FormRules.atLeastOne<String>(
        ['email', 'phone'],
        'Provide at least one contact method',
      );

      final result = rule.validate({'email': '', 'phone': ''});
      expect(result, isNotNull);
      expect(result!['email'], 'Provide at least one contact method');
      expect(result['phone'], 'Provide at least one contact method');
    });

    test('handles null values correctly', () {
      final rule = FormRules.atLeastOne<String>(
        ['email', 'phone'],
        'Required',
      );

      final result = rule.validate({'email': null, 'phone': null});
      expect(result, isNotNull);
    });
  });

  group('FormRules.allEqual', () {
    test('passes when all fields have the same value', () {
      final rule = FormRules.allEqual<String>(
        ['password', 'confirmPassword'],
        'Passwords must match',
      );

      final result = rule.validate({
        'password': 'pass123',
        'confirmPassword': 'pass123',
      });
      expect(result, isNull);
    });

    test('fails when fields have different values', () {
      final rule = FormRules.allEqual<String>(
        ['password', 'confirmPassword'],
        'Passwords must match',
      );

      final result = rule.validate({
        'password': 'pass123',
        'confirmPassword': 'pass456',
      });
      expect(result, isNotNull);
      expect(result!['confirmPassword'], 'Passwords must match');
    });

    test('works with more than two fields', () {
      final rule = FormRules.allEqual<String>(
        ['field1', 'field2', 'field3'],
        'All fields must match',
      );

      final result1 = rule.validate({
        'field1': 'value',
        'field2': 'value',
        'field3': 'value',
      });
      expect(result1, isNull);

      final result2 = rule.validate({
        'field1': 'value',
        'field2': 'value',
        'field3': 'different',
      });
      expect(result2, isNotNull);
      expect(result2!['field2'], 'All fields must match');
      expect(result2['field3'], 'All fields must match');
    });
  });

  group('FormRules.custom', () {
    test('validates with custom predicate', () {
      final rule = FormRules.custom<String>(
        predicate: (values) {
          final start = values['startDate'] as DateTime?;
          final end = values['endDate'] as DateTime?;
          return start != null && end != null && start.isBefore(end);
        },
        error: 'End date must be after start date',
        errorFields: ['endDate'],
      );

      final result1 = rule.validate({
        'startDate': DateTime(2024, 1, 1),
        'endDate': DateTime(2024, 1, 10),
      });
      expect(result1, isNull);

      final result2 = rule.validate({
        'startDate': DateTime(2024, 1, 10),
        'endDate': DateTime(2024, 1, 1),
      });
      expect(result2, isNotNull);
      expect(result2!['endDate'], 'End date must be after start date');
    });

    test('returns generic form error when no fields specified', () {
      final rule = FormRules.custom<String>(
        predicate: (values) => false,
        error: 'Form is invalid',
      );

      final result = rule.validate({});
      expect(result, isNotNull);
      expect(result!['_form'], 'Form is invalid');
    });
  });

  group('FormRules.when', () {
    test('validates field only when condition is met', () {
      final rule = FormRules.when<String>(
        condition: (values) => values['country'] == 'US',
        field: 'zipCode',
        validator: (value) => value?.toString().length == 5,
        error: 'US ZIP code must be 5 digits',
      );

      // Condition met, valid zip
      final result1 = rule.validate({'country': 'US', 'zipCode': '12345'});
      expect(result1, isNull);

      // Condition met, invalid zip
      final result2 = rule.validate({'country': 'US', 'zipCode': '123'});
      expect(result2, isNotNull);
      expect(result2!['zipCode'], 'US ZIP code must be 5 digits');

      // Condition not met, invalid zip but should pass
      final result3 = rule.validate({'country': 'CA', 'zipCode': '123'});
      expect(result3, isNull);
    });

    test('handles null values in condition', () {
      final rule = FormRules.when<String>(
        condition: (values) => values['requireAddress'] == true,
        field: 'address',
        validator: (value) => value != null && value.toString().isNotEmpty,
        error: 'Address is required',
      );

      final result1 = rule.validate({'requireAddress': true, 'address': ''});
      expect(result1, isNotNull);

      final result2 = rule.validate({'requireAddress': false, 'address': ''});
      expect(result2, isNull);
    });
  });
}
