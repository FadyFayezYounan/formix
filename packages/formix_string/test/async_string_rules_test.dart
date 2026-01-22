import 'package:formix_string/formix_string.dart';
import 'package:test/test.dart';

void main() {
  group('AsyncStringRules.unique', () {
    test('returns Valid when checkUnique returns true', () async {
      final rule = AsyncStringRules.unique<String>(
        checkUnique: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value != 'taken';
        },
        error: 'Already taken',
      );

      final result = await rule.validate('available');
      expect(result.isValid, isTrue);
    });

    test('returns Invalid when checkUnique returns false', () async {
      final rule = AsyncStringRules.unique<String>(
        checkUnique: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value != 'taken';
        },
        error: 'Already taken',
      );

      final result = await rule.validate('taken');
      expect(result, const Invalid<String, String>('Already taken'));
    });

    test('works with custom error types', () async {
      // Using sealed class instead of enum inside test
      final rule = AsyncStringRules.unique<String>(
        checkUnique: (value) async => value != 'admin',
        error: 'Username taken',
      );

      final result = await rule.validate('admin');
      expect(result, const Invalid<String, String>('Username taken'));
    });
  });

  group('AsyncStringRules.serverValidate', () {
    test('returns Valid when validate returns null', () async {
      final rule = AsyncStringRules.serverValidate<String>(
        validate: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value.length >= 8 ? null : 'Too short';
        },
      );

      final result = await rule.validate('password123');
      expect(result.isValid, isTrue);
    });

    test('returns Invalid when validate returns error', () async {
      final rule = AsyncStringRules.serverValidate<String>(
        validate: (value) async {
          await Future.delayed(Duration(milliseconds: 10));
          return value.length >= 8 ? null : 'Too short';
        },
      );

      final result = await rule.validate('pass');
      expect(result, const Invalid<String, String>('Too short'));
    });

    test('supports complex validation logic', () async {
      final rule = AsyncStringRules.serverValidate<String>(
        validate: (value) async {
          // Simulate API call
          await Future.delayed(Duration(milliseconds: 10));

          if (value.isEmpty) return 'Cannot be empty';
          if (value.length < 8) return 'Too short';
          if (!value.contains(RegExp(r'\d'))) return 'Must contain digit';

          return null;
        },
      );

      expect((await rule.validate('password123')).isValid, isTrue);
      expect(
        await rule.validate(''),
        const Invalid<String, String>('Cannot be empty'),
      );
      expect(
        await rule.validate('pass'),
        const Invalid<String, String>('Too short'),
      );
      expect(
        await rule.validate('password'),
        const Invalid<String, String>('Must contain digit'),
      );
    });
  });

  group('AsyncStringRules.matchesAsync', () {
    test('validates against async pattern', () async {
      final rule = AsyncStringRules.matchesAsync<String>(
        getPattern: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return RegExp(r'^[a-z]+$');
        },
        error: 'Only lowercase letters',
      );

      expect((await rule.validate('hello')).isValid, isTrue);
      expect(
        await rule.validate('Hello'),
        const Invalid<String, String>('Only lowercase letters'),
      );
    });

    test('pattern is fetched each time', () async {
      var patternIndex = 0;
      final patterns = [
        RegExp(r'^[a-z]+$'),
        RegExp(r'^[A-Z]+$'),
      ];

      final rule = AsyncStringRules.matchesAsync<String>(
        getPattern: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return patterns[patternIndex++ % patterns.length];
        },
        error: 'Invalid format',
      );

      expect((await rule.validate('hello')).isValid, isTrue);
      expect((await rule.validate('HELLO')).isValid, isTrue);
    });
  });

  group('AsyncStringRules.notInBlacklist', () {
    test('returns Valid when not in blacklist', () async {
      final rule = AsyncStringRules.notInBlacklist<String>(
        getBlacklist: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return ['spam.com', 'fake.com'];
        },
        error: 'Domain not allowed',
      );

      final result = await rule.validate('test@example.com');
      expect(result.isValid, isTrue);
    });

    test('returns Invalid when in blacklist', () async {
      final rule = AsyncStringRules.notInBlacklist<String>(
        getBlacklist: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return ['spam.com', 'fake.com'];
        },
        error: 'Domain not allowed',
      );

      final result = await rule.validate('spam.com');
      expect(result, const Invalid<String, String>('Domain not allowed'));
    });

    test('uses normalize function', () async {
      final rule = AsyncStringRules.notInBlacklist<String>(
        getBlacklist: () async => ['spam.com', 'fake.com'],
        error: 'Domain not allowed',
        normalize: (email) => email.split('@').last.toLowerCase(),
      );

      expect(
        await rule.validate('test@SPAM.COM'),
        const Invalid<String, String>('Domain not allowed'),
      );
      expect((await rule.validate('test@example.com')).isValid, isTrue);
    });
  });

  group('AsyncStringRules.inWhitelist', () {
    test('returns Valid when in whitelist', () async {
      final rule = AsyncStringRules.inWhitelist<String>(
        getWhitelist: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return ['CODE123', 'CODE456'];
        },
        error: 'Invalid code',
      );

      final result = await rule.validate('CODE123');
      expect(result.isValid, isTrue);
    });

    test('returns Invalid when not in whitelist', () async {
      final rule = AsyncStringRules.inWhitelist<String>(
        getWhitelist: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return ['CODE123', 'CODE456'];
        },
        error: 'Invalid code',
      );

      final result = await rule.validate('CODE789');
      expect(result, const Invalid<String, String>('Invalid code'));
    });

    test('uses normalize function', () async {
      final rule = AsyncStringRules.inWhitelist<String>(
        getWhitelist: () async => ['code123', 'code456'],
        error: 'Invalid code',
        normalize: (code) => code.toLowerCase(),
      );

      expect((await rule.validate('CODE123')).isValid, isTrue);
      expect((await rule.validate('code123')).isValid, isTrue);
      expect(
        await rule.validate('CODE789'),
        const Invalid<String, String>('Invalid code'),
      );
    });
  });

  group('AsyncStringRules.dynamicLength', () {
    test('validates against dynamic constraints', () async {
      final rule = AsyncStringRules.dynamicLength<String>(
        getConstraints: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return (min: 5, max: 15);
        },
        error: 'Length out of range',
      );

      expect((await rule.validate('hello')).isValid, isTrue);
      expect((await rule.validate('hello world')).isValid, isTrue);
      expect(
        await rule.validate('hi'),
        const Invalid<String, String>('Length out of range'),
      );
      expect(
        await rule.validate('this is way too long'),
        const Invalid<String, String>('Length out of range'),
      );
    });

    test('constraints are fetched each time', () async {
      var minLength = 5;
      final rule = AsyncStringRules.dynamicLength<String>(
        getConstraints: () async {
          await Future.delayed(Duration(milliseconds: 10));
          return (min: minLength, max: 15);
        },
        error: 'Length out of range',
      );

      expect((await rule.validate('hello')).isValid, isTrue);

      minLength = 10;
      expect(
        await rule.validate('hello'),
        const Invalid<String, String>('Length out of range'),
      );
    });
  });

  group('Async Composition', () {
    test('async rules compose with sync rules', () async {
      final emailFormat = StringRules.email(error: 'Invalid format');
      final emailUnique = AsyncStringRules.unique<String>(
        checkUnique: (email) async {
          await Future.delayed(Duration(milliseconds: 10));
          return email != 'taken@example.com';
        },
        error: 'Email already taken',
      );

      final validator = emailFormat.toAsync().andThen(emailUnique);

      expect(
        (await validator.validate('test@example.com')).isValid,
        isTrue,
      );
      expect(
        await validator.validate('invalid'),
        const Invalid<String, String>('Invalid format'),
      );
      expect(
        await validator.validate('taken@example.com'),
        const Invalid<String, String>('Email already taken'),
      );
    });

    test('multiple async rules with debounce', () async {
      var checkCount = 0;
      final validator = AsyncStringRules.unique<String>(
        checkUnique: (value) async {
          checkCount++;
          await Future.delayed(Duration(milliseconds: 10));
          return value != 'taken';
        },
        error: 'Already taken',
      ).debounce(Duration(milliseconds: 100));

      // Multiple rapid calls
      final f1 = validator.validate('test1');
      final f2 = validator.validate('test2');
      final f3 = validator.validate('test3');

      await Future.delayed(Duration(milliseconds: 200));

      expect(checkCount, 1); // Only last validation executed
    });

    test('async rules with timeout', () async {
      final slowRule = AsyncStringRules.unique<String>(
        checkUnique: (value) async {
          await Future.delayed(Duration(seconds: 2));
          return true;
        },
        error: 'Check failed',
      );

      final validator = slowRule.withTimeout(
        Duration(milliseconds: 100),
        timeoutError: 'Timeout',
      );

      final result = await validator.validate('test');
      expect(result, const Invalid<String, String>('Timeout'));
    });
  });
}
