import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('AsyncPredicateRule', () {
    test('returns Valid when async predicate is true', () async {
      final rule = AsyncPredicateRule<String, String>(
        predicate: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value.isNotEmpty;
        },
        error: 'Cannot be empty',
      );

      final result = await rule.validate('hello');
      expect(result, const Valid<String, String>('hello'));
    });

    test('returns Invalid when async predicate is false', () async {
      final rule = AsyncPredicateRule<String, String>(
        predicate: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value.isNotEmpty;
        },
        error: 'Cannot be empty',
      );

      final result = await rule.validate('');
      expect(result, const Invalid<String, String>('Cannot be empty'));
    });

    test('handles predicate errors gracefully', () async {
      final rule = AsyncPredicateRule<String, String>(
        predicate: (value) async {
          throw Exception('Network error');
        },
        error: 'Validation failed',
      );

      final result = await rule.validate('test');
      expect(result, const Invalid<String, String>('Validation failed'));
    });
  });

  group('AsyncFunctionRule', () {
    test('returns result from async validator function', () async {
      final rule = AsyncFunctionRule<int, String>(
        validator: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          if (value < 0) return const Invalid('Must be non-negative');
          if (value > 100) return const Invalid('Must be at most 100');
          return Valid(value);
        },
      );

      expect(
        await rule.validate(-1),
        const Invalid<int, String>('Must be non-negative'),
      );
      expect(await rule.validate(50), const Valid<int, String>(50));
      expect(
        await rule.validate(150),
        const Invalid<int, String>('Must be at most 100'),
      );
    });

    test('propagates exceptions from validator', () async {
      final rule = AsyncFunctionRule<String, String>(
        validator: (value) async {
          throw Exception('API error');
        },
      );

      expect(
        () => rule.validate('test'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('AsyncAllOf', () {
    final notEmpty = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final minLength = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.length >= 3,
      error: 'Must be at least 3 characters',
    );

    test('returns Valid when all async rules pass', () async {
      final validator = AsyncAllOf([notEmpty, minLength]);
      final result = await validator.validate('hello');
      expect(result, const Valid<String, String>('hello'));
    });

    test('returns first error on failure', () async {
      final validator = AsyncAllOf([notEmpty, minLength]);
      final result = await validator.validate('');
      expect(result, const Invalid<String, String>('Cannot be empty'));
    });

    test('returns Valid for empty validator list', () async {
      final validator = AsyncAllOf<String, String>([]);
      final result = await validator.validate('test');
      expect(result.isValid, isTrue);
    });
  });

  group('AsyncAllOfCollect', () {
    final notEmpty = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.contains('@'),
      error: 'Must contain @',
    );

    test('collects all errors from async validators', () async {
      final validator = AsyncAllOfCollect([notEmpty, hasAt]);
      final result = await validator.validate('');
      expect(result.errors, ['Cannot be empty', 'Must contain @']);
    });

    test('returns single Invalid for one error', () async {
      final validator = AsyncAllOfCollect([notEmpty, hasAt]);
      final result = await validator.validate('test');
      expect(result, const Invalid<String, String>('Must contain @'));
    });

    test('returns Valid when all pass', () async {
      final validator = AsyncAllOfCollect([notEmpty, hasAt]);
      final result = await validator.validate('test@example.com');
      expect(result.isValid, isTrue);
    });
  });

  group('AsyncAnyOf', () {
    final isEmail = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.contains('@'),
      error: 'Not an email',
    );
    final isPhone = AsyncPredicateRule<String, String>(
      predicate: (v) async => RegExp(r'^\d{10}$').hasMatch(v),
      error: 'Not a phone',
    );

    test('returns Valid when any async rule passes', () async {
      final validator = AsyncAnyOf([isEmail, isPhone]);
      expect((await validator.validate('test@example.com')).isValid, isTrue);
      expect((await validator.validate('1234567890')).isValid, isTrue);
    });

    test('returns last error when all fail', () async {
      final validator = AsyncAnyOf([isEmail, isPhone]);
      final result = await validator.validate('invalid');
      expect(result, const Invalid<String, String>('Not a phone'));
    });

    test('uses fallbackError when provided', () async {
      final validator = AsyncAnyOf(
        [isEmail, isPhone],
        fallbackError: 'Invalid contact',
      );
      final result = await validator.validate('invalid');
      expect(result, const Invalid<String, String>('Invalid contact'));
    });

    test('returns Valid for empty validator list', () async {
      final validator = AsyncAnyOf<String, String>([]);
      final result = await validator.validate('test');
      expect(result.isValid, isTrue);
    });
  });

  group('AsyncAnyOfCollect', () {
    final isEmail = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.contains('@'),
      error: 'Not an email',
    );
    final isPhone = AsyncPredicateRule<String, String>(
      predicate: (v) async => RegExp(r'^\d{10}$').hasMatch(v),
      error: 'Not a phone',
    );

    test('returns Valid when any rule passes', () async {
      final validator = AsyncAnyOfCollect([isEmail, isPhone]);
      final result = await validator.validate('test@example.com');
      expect(result.isValid, isTrue);
    });

    test('collects all errors when all fail', () async {
      final validator = AsyncAnyOfCollect([isEmail, isPhone]);
      final result = await validator.validate('invalid');
      expect(result.errors, ['Not an email', 'Not a phone']);
    });
  });

  group('AsyncChain', () {
    final notEmpty = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = AsyncPredicateRule<String, String>(
      predicate: (v) async {
        await Future.delayed(Duration(milliseconds: 10));
        return v.contains('@');
      },
      error: 'Must contain @',
    );

    test('chains async validators sequentially', () async {
      final validator = AsyncChain([notEmpty, hasAt]);
      final result = await validator.validate('test@example.com');
      expect(result.isValid, isTrue);
    });

    test('stops on first failure', () async {
      final validator = AsyncChain([notEmpty, hasAt]);
      final result = await validator.validate('');
      expect(result, const Invalid<String, String>('Cannot be empty'));
    });

    test('returns Valid for empty chain', () async {
      final validator = AsyncChain<String, String>([]);
      final result = await validator.validate('test');
      expect(result.isValid, isTrue);
    });
  });

  group('AsyncFormixExtensions', () {
    final notEmpty = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.isNotEmpty,
      error: 'Cannot be empty',
    );
    final hasAt = AsyncPredicateRule<String, String>(
      predicate: (v) async => v.contains('@'),
      error: 'Must contain @',
    );

    test('andThen chains async validators', () async {
      final validator = notEmpty.andThen(hasAt);
      expect((await validator.validate('test@example.com')).isValid, isTrue);
      expect(
        await validator.validate(''),
        const Invalid<String, String>('Cannot be empty'),
      );
    });

    test('withTimeout returns error on timeout', () async {
      final slowValidator = AsyncPredicateRule<String, String>(
        predicate: (v) async {
          await Future.delayed(Duration(seconds: 2));
          return true;
        },
        error: 'Failed',
      );

      final validator = slowValidator.withTimeout(
        Duration(milliseconds: 100),
        timeoutError: 'Timeout',
      );

      final result = await validator.validate('test');
      expect(result, const Invalid<String, String>('Timeout'));
    });

    test('withTimeout succeeds when validation completes in time', () async {
      final fastValidator = AsyncPredicateRule<String, String>(
        predicate: (v) async {
          await Future.delayed(Duration(milliseconds: 10));
          return v.isNotEmpty;
        },
        error: 'Failed',
      );

      final validator = fastValidator.withTimeout(
        Duration(milliseconds: 500),
        timeoutError: 'Timeout',
      );

      final result = await validator.validate('test');
      expect(result.isValid, isTrue);
    });

    test('debounce delays validation', () async {
      var callCount = 0;
      final validator = AsyncPredicateRule<String, String>(
        predicate: (v) async {
          callCount++;
          return v.isNotEmpty;
        },
        error: 'Failed',
      ).debounce(Duration(milliseconds: 100));

      // Multiple rapid calls
      final future1 = validator.validate('test1');
      final future2 = validator.validate('test2');
      final future3 = validator.validate('test3');

      // Wait for debounce
      await Future.delayed(Duration(milliseconds: 200));

      expect(callCount, 1); // Only last validation should execute
    });

    test('mapError transforms async error types', () async {
      final validator = hasAt.mapError((e) => e.length);
      final result = await validator.validate('invalid');
      expect(result, const Invalid<String, int>(14)); // 'Must contain @'.length
    });
  });

  group('SyncToAsyncExtension', () {
    test('converts sync validator to async', () async {
      final syncValidator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Cannot be empty',
      );

      final asyncValidator = syncValidator.toAsync();
      final result = await asyncValidator.validate('test');
      expect(result.isValid, isTrue);
    });

    test('converted validator can be composed with async validators', () async {
      final syncValidator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Cannot be empty',
      );

      final asyncCheck = AsyncPredicateRule<String, String>(
        predicate: (v) async {
          await Future.delayed(Duration(milliseconds: 10));
          return v.contains('@');
        },
        error: 'Must contain @',
      );

      final combined = syncValidator.toAsync().andThen(asyncCheck);
      final result = await combined.validate('test@example.com');
      expect(result.isValid, isTrue);
    });
  });
}
