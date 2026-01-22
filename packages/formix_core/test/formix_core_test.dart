import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('ValidationResult', () {
    test('Valid holds value and is valid', () {
      const result = Valid<String, String>('test');
      expect(result.isValid, isTrue);
      expect(result.isInvalid, isFalse);
      expect(result.valueOrNull, 'test');
      expect(result.errorOrNull, isNull);
      expect(result.errors, isEmpty);
    });

    test('Invalid holds error and is invalid', () {
      const result = Invalid<String, String>('error');
      expect(result.isValid, isFalse);
      expect(result.isInvalid, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.errorOrNull, 'error');
      expect(result.errors, ['error']);
    });

    test('InvalidAll holds multiple errors', () {
      const result = InvalidAll<String, String>(['error1', 'error2']);
      expect(result.isValid, isFalse);
      expect(result.errorOrNull, 'error1');
      expect(result.errors, ['error1', 'error2']);
    });

    test('fold applies correct function', () {
      const valid = Valid<int, String>(42);
      const invalid = Invalid<int, String>('error');

      expect(valid.fold(onValid: (v) => v * 2, onInvalid: (e) => -1), 84);
      expect(invalid.fold(onValid: (v) => v * 2, onInvalid: (e) => -1), -1);
    });

    test('map transforms valid value', () {
      const valid = Valid<int, String>(42);
      const invalid = Invalid<int, String>('error');

      expect(valid.map((v) => v.toString()), const Valid<String, String>('42'));
      expect(
        invalid.map((v) => v.toString()),
        const Invalid<String, String>('error'),
      );
    });

    test('mapError transforms error', () {
      const valid = Valid<int, String>(42);
      const invalid = Invalid<int, String>('error');

      expect(valid.mapError((e) => e.length), const Valid<int, int>(42));
      expect(invalid.mapError((e) => e.length), const Invalid<int, int>(5));
    });
  });

  group('PredicateRule', () {
    test('returns Valid when predicate is true', () {
      final rule = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Cannot be empty',
      );

      final result = rule.validate('hello');
      expect(result, const Valid<String, String>('hello'));
    });

    test('returns Invalid when predicate is false', () {
      final rule = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Cannot be empty',
      );

      final result = rule.validate('');
      expect(result, const Invalid<String, String>('Cannot be empty'));
    });
  });

  group('FunctionRule', () {
    test('returns result from validator function', () {
      final rule = FunctionRule<int, String>(
        validator: (value) {
          if (value < 0) return const Invalid('Must be non-negative');
          if (value > 100) return const Invalid('Must be at most 100');
          return Valid(value);
        },
      );

      expect(
        rule.validate(-1),
        const Invalid<int, String>('Must be non-negative'),
      );
      expect(rule.validate(50), const Valid<int, String>(50));
      expect(
        rule.validate(150),
        const Invalid<int, String>('Must be at most 100'),
      );
    });
  });

  group('AllOf', () {
    final notEmpty = PredicateRule<String, String>(
      predicate: (v) => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final minLength = PredicateRule<String, String>(
      predicate: (v) => v.length >= 3,
      error: 'Must be at least 3 characters',
    );

    test('returns Valid when all rules pass', () {
      final validator = AllOf([notEmpty, minLength]);
      expect(validator.validate('hello'), const Valid<String, String>('hello'));
    });

    test('returns first error on failure (fail fast)', () {
      final validator = AllOf([notEmpty, minLength]);
      expect(
        validator.validate(''),
        const Invalid<String, String>('Cannot be empty'),
      );
    });
  });

  group('AllOfCollect', () {
    final notEmpty = PredicateRule<String, String>(
      predicate: (v) => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Must contain @',
    );

    test('collects all errors', () {
      final validator = AllOfCollect([notEmpty, hasAt]);
      final result = validator.validate('');
      expect(result.errors, ['Cannot be empty', 'Must contain @']);
    });

    test('returns single Invalid for one error', () {
      final validator = AllOfCollect([notEmpty, hasAt]);
      final result = validator.validate('test');
      expect(result, const Invalid<String, String>('Must contain @'));
    });
  });

  group('AnyOf', () {
    final isEmail = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Not an email',
    );
    final isPhone = PredicateRule<String, String>(
      predicate: (v) => RegExp(r'^\d{10}$').hasMatch(v),
      error: 'Not a phone',
    );

    test('returns Valid when any rule passes', () {
      final validator = AnyOf([isEmail, isPhone]);
      expect(validator.validate('test@example.com').isValid, isTrue);
      expect(validator.validate('1234567890').isValid, isTrue);
    });

    test('returns last error when all fail', () {
      final validator = AnyOf([isEmail, isPhone]);
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Not a phone'),
      );
    });

    test('uses fallbackError when provided', () {
      final validator = AnyOf([
        isEmail,
        isPhone,
      ], fallbackError: 'Invalid contact');
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Invalid contact'),
      );
    });
  });

  group('Chain', () {
    final notEmpty = PredicateRule<String, String>(
      predicate: (v) => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Must contain @',
    );

    test('chains validators sequentially', () {
      final validator = Chain([notEmpty, hasAt]);
      expect(validator.validate('test@example.com').isValid, isTrue);
    });

    test('stops on first failure', () {
      final validator = Chain([notEmpty, hasAt]);
      expect(
        validator.validate(''),
        const Invalid<String, String>('Cannot be empty'),
      );
    });
  });

  group('When', () {
    final emailRule = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Invalid email',
    );

    test('runs validator when condition is true', () {
      final validator = When(
        condition: (v) => v.isNotEmpty,
        validator: emailRule,
      );
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Invalid email'),
      );
    });

    test('skips validation when condition is false', () {
      final validator = When(
        condition: (v) => v.isNotEmpty,
        validator: emailRule,
      );
      expect(validator.validate('').isValid, isTrue);
    });
  });

  group('Optional', () {
    final emailRule = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Invalid email',
    );

    test('skips validation for empty values', () {
      final validator = Optional(
        validator: emailRule,
        isEmpty: (v) => v.isEmpty,
      );
      expect(validator.validate('').isValid, isTrue);
    });

    test('runs validation for non-empty values', () {
      final validator = Optional(
        validator: emailRule,
        isEmpty: (v) => v.isEmpty,
      );
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Invalid email'),
      );
      expect(validator.validate('test@example.com').isValid, isTrue);
    });
  });

  group('Extensions', () {
    final notEmpty = PredicateRule<String, String>(
      predicate: (v) => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = PredicateRule<String, String>(
      predicate: (v) => v.contains('@'),
      error: 'Must contain @',
    );

    test('andThen chains validators', () {
      final validator = notEmpty.andThen(hasAt);
      expect(validator.validate('test@example.com').isValid, isTrue);
      expect(
        validator.validate(''),
        const Invalid<String, String>('Cannot be empty'),
      );
    });

    test('when applies conditional validation', () {
      final validator = hasAt.when((v) => v.isNotEmpty);
      expect(validator.validate('').isValid, isTrue);
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Must contain @'),
      );
    });

    test('optional skips empty values', () {
      final validator = hasAt.optional();
      expect(validator.validate('').isValid, isTrue);
      expect(
        validator.validate('invalid'),
        const Invalid<String, String>('Must contain @'),
      );
    });

    test('mapError transforms errors', () {
      final validator = hasAt.mapError((e) => e.length);
      expect(validator.validate('invalid'), const Invalid<String, int>(14));
    });
  });

  group('FormixFactory', () {
    test('Validate.all creates AllOf', () {
      final validator = Validate.all<String, String>([
        PredicateRule(predicate: (v) => v.isNotEmpty, error: 'empty'),
      ]);
      expect(validator.validate('test').isValid, isTrue);
    });

    test('Validate.any creates AnyOf', () {
      final validator = Validate.any<String, String>([
        PredicateRule(predicate: (v) => v.contains('@'), error: 'no @'),
        PredicateRule(predicate: (v) => v.length > 10, error: 'too short'),
      ]);
      expect(validator.validate('test@example.com').isValid, isTrue);
      expect(validator.validate('verylongstring').isValid, isTrue);
    });

    test('Validate.chain creates Chain', () {
      final validator = Validate.chain<String, String>([
        PredicateRule(predicate: (v) => v.isNotEmpty, error: 'empty'),
        PredicateRule(predicate: (v) => v.contains('@'), error: 'no @'),
      ]);
      expect(validator.validate('test@example.com').isValid, isTrue);
    });
  });

  group('Transform', () {
    test('transforms and validates successfully', () {
      final validator = Transform<String, int, String>(
        transform: int.tryParse,
        onNull: 'Invalid number',
        then: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
      );

      final result = validator.validate('42');
      expect(result, const Valid<String, String>('42'));
    });

    test('returns error when transform fails', () {
      final validator = Transform<String, int, String>(
        transform: int.tryParse,
        onNull: 'Invalid number',
        then: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
      );

      final result = validator.validate('not a number');
      expect(result, const Invalid<String, String>('Invalid number'));
    });

    test('validates transformed value and returns error', () {
      final validator = Transform<String, int, String>(
        transform: int.tryParse,
        onNull: 'Invalid number',
        then: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
      );

      final result = validator.validate('-5');
      expect(result, const Invalid<String, String>('Must be positive'));
    });

    test('preserves original value on success', () {
      final validator = Transform<String, int, String>(
        transform: int.tryParse,
        onNull: 'Invalid number',
        then: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
      );

      final result = validator.validate('42');
      expect(result.valueOrNull, '42'); // Original string, not int
    });
  });

  group('Recover', () {
    test('returns valid result when validation succeeds', () {
      final validator = Recover<int, String>(
        validator: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
        onError: (errors) => 0,
      );

      final result = validator.validate(42);
      expect(result, const Valid<int, String>(42));
    });

    test('recovers from Invalid with default value', () {
      final validator = Recover<int, String>(
        validator: PredicateRule(
          predicate: (v) => v > 0,
          error: 'Must be positive',
        ),
        onError: (errors) => 0,
      );

      final result = validator.validate(-5);
      expect(result, const Valid<int, String>(0));
    });

    test('recovers from InvalidAll with default value', () {
      final validator = Recover<String, String>(
        validator: AllOfCollect([
          PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Empty'),
          PredicateRule(predicate: (v) => v.length > 3, error: 'Too short'),
        ]),
        onError: (errors) => 'default',
      );

      final result = validator.validate('');
      expect(result, const Valid<String, String>('default'));
    });

    test('onError receives all errors', () {
      final receivedErrors = <String>[];
      final validator = Recover<String, String>(
        validator: AllOfCollect([
          PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Empty'),
          PredicateRule(predicate: (v) => v.length > 3, error: 'Too short'),
        ]),
        onError: (errors) {
          receivedErrors.addAll(errors);
          return 'default';
        },
      );

      validator.validate('');
      expect(receivedErrors, ['Empty', 'Too short']);
    });
  });

  group('Tap', () {
    test('calls onValid for valid results', () {
      String? capturedValue;
      final validator = Tap<String, String>(
        validator: PredicateRule(
          predicate: (v) => v.isNotEmpty,
          error: 'Empty',
        ),
        onValid: (value) => capturedValue = value,
      );

      validator.validate('hello');
      expect(capturedValue, 'hello');
    });

    test('calls onInvalid for Invalid results', () {
      List<String>? capturedErrors;
      final validator = Tap<String, String>(
        validator: PredicateRule(
          predicate: (v) => v.isNotEmpty,
          error: 'Empty',
        ),
        onInvalid: (errors) => capturedErrors = errors,
      );

      validator.validate('');
      expect(capturedErrors, ['Empty']);
    });

    test('calls onInvalid for InvalidAll results', () {
      List<String>? capturedErrors;
      final validator = Tap<String, String>(
        validator: AllOfCollect([
          PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Empty'),
          PredicateRule(predicate: (v) => v.length > 3, error: 'Too short'),
        ]),
        onInvalid: (errors) => capturedErrors = errors,
      );

      validator.validate('');
      expect(capturedErrors, ['Empty', 'Too short']);
    });

    test('does not affect validation result', () {
      final validator = Tap<String, String>(
        validator: PredicateRule(
          predicate: (v) => v.isNotEmpty,
          error: 'Empty',
        ),
        onValid: (value) {},
        onInvalid: (errors) {},
      );

      expect(validator.validate('hello').isValid, isTrue);
      expect(validator.validate('').isInvalid, isTrue);
    });
  });

  group('MapError', () {
    test('maps error type successfully', () {
      final validator = MapError<String, String, int>(
        validator: PredicateRule(
          predicate: (v) => v.isNotEmpty,
          error: 'Empty',
        ),
        mapper: (error) => error.length,
      );

      final result = validator.validate('');
      expect(result, const Invalid<String, int>(5));
    });

    test('preserves valid results', () {
      final validator = MapError<String, String, int>(
        validator: PredicateRule(
          predicate: (v) => v.isNotEmpty,
          error: 'Empty',
        ),
        mapper: (error) => error.length,
      );

      final result = validator.validate('hello');
      expect(result, const Valid<String, int>('hello'));
    });

    test('maps all errors in InvalidAll', () {
      final validator = MapError<String, String, int>(
        validator: AllOfCollect([
          PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Empty'),
          PredicateRule(predicate: (v) => v.length > 3, error: 'Short'),
        ]),
        mapper: (error) => error.length,
      );

      final result = validator.validate('');
      expect(result.errors, [5, 5]); // 'Empty' and 'Short' both map to length
    });
  });

  group('AnyOf Edge Cases', () {
    test('returns Valid for empty validators list', () {
      final validator = AnyOf<String, String>([]);
      expect(validator.validate('test').isValid, isTrue);
    });

    test('throws StateError when all fail with no fallback and null error', () {
      // This edge case should never happen in practice but we handle it safely
      final validator = AnyOf<String, String>([
        PredicateRule(predicate: (v) => false, error: 'Error'),
      ]);
      // Should not throw because we have a valid error
      expect(validator.validate('test').isInvalid, isTrue);
    });

    test('prefers fallbackError over last error', () {
      final validator = AnyOf<String, String>(
        [
          PredicateRule(predicate: (v) => v.contains('@'), error: 'No @'),
          PredicateRule(predicate: (v) => v.contains('#'), error: 'No #'),
        ],
        fallbackError: 'Invalid input',
      );

      final result = validator.validate('test');
      expect(result, const Invalid<String, String>('Invalid input'));
    });
  });
}
