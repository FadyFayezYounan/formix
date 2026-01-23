import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('Lazy', () {
    test('runs validation on first call', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return value.isNotEmpty ? Valid(value) : const Invalid('empty');
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.validate('test'), const Valid<String, String>('test'));
      expect(callCount, 1);
    });

    test('skips validation when value unchanged', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      lazy.validate('test');
      expect(callCount, 1);

      lazy.validate('test');
      expect(callCount, 1); // Still 1

      lazy.validate('test');
      expect(callCount, 1); // Still 1
    });

    test('runs validation when value changes', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      lazy.validate('a');
      expect(callCount, 1);

      lazy.validate('b');
      expect(callCount, 2);

      lazy.validate('c');
      expect(callCount, 3);
    });

    test('caches Invalid results too', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return const Invalid('error');
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.validate('test'), const Invalid<String, String>('error'));
      expect(callCount, 1);

      expect(lazy.validate('test'), const Invalid<String, String>('error'));
      expect(callCount, 1); // Cached
    });

    test('markDirty forces re-validation', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      lazy.validate('test');
      expect(callCount, 1);

      lazy.markDirty();

      lazy.validate('test');
      expect(callCount, 2); // Re-validated despite same value
    });

    test('reset clears all state', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      lazy.validate('test');
      expect(lazy.lastValue, 'test');
      expect(lazy.lastResult, const Valid<String, String>('test'));
      expect(lazy.hasValidated, isTrue);

      lazy.reset();

      expect(lazy.lastValue, isNull);
      expect(lazy.lastResult, isNull);
      expect(lazy.hasValidated, isFalse);
      expect(lazy.isDirty, isFalse);

      lazy.validate('test');
      expect(callCount, 2); // Re-validated after reset
    });

    test('custom equals function for comparison', () {
      var callCount = 0;
      final validator = FunctionRule<_User, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<_User, String>(
        validator: validator,
        equals: (a, b) => a.id == b.id,
      );

      final user1 = _User(id: 1, name: 'Alice');
      final user2 = _User(id: 1, name: 'Alice Updated');
      final user3 = _User(id: 2, name: 'Bob');

      lazy.validate(user1);
      expect(callCount, 1);

      // Same ID, different name - should skip (using custom equals)
      lazy.validate(user2);
      expect(callCount, 1);

      // Different ID - should validate
      lazy.validate(user3);
      expect(callCount, 2);
    });

    test('hasValidated tracks validation state', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.hasValidated, isFalse);

      lazy.validate('test');
      expect(lazy.hasValidated, isTrue);
    });

    test('isDirty tracks dirty state', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.isDirty, isFalse);

      lazy.validate('test');
      expect(lazy.isDirty, isFalse);

      lazy.markDirty();
      expect(lazy.isDirty, isTrue);

      lazy.validate('test');
      expect(lazy.isDirty, isFalse); // Cleared after validation
    });

    test('lastValue returns last validated value', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.lastValue, isNull);

      lazy.validate('first');
      expect(lazy.lastValue, 'first');

      lazy.validate('second');
      expect(lazy.lastValue, 'second');
    });

    test('lastResult returns last validation result', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final lazy = Lazy<String, String>(validator: validator);

      expect(lazy.lastResult, isNull);

      lazy.validate('test');
      expect(lazy.lastResult, const Valid<String, String>('test'));

      lazy.validate('');
      expect(lazy.lastResult, const Invalid<String, String>('empty'));
    });

    test('handles null-like values correctly', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Lazy<String, String>(validator: validator);

      lazy.validate('');
      expect(callCount, 1);

      lazy.validate('');
      expect(callCount, 1); // Empty string is still equal to empty string
    });
  });

  group('Lazy extension', () {
    test('.lazy() creates lazy validator', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = validator.lazy();

      lazy.validate('test');
      lazy.validate('test');
      expect(callCount, 1);
    });

    test('.lazy(equals:) uses custom equality', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      // Case-insensitive comparison
      final lazy = validator.lazy(
        equals: (a, b) => a.toLowerCase() == b.toLowerCase(),
      );

      lazy.validate('Test');
      expect(callCount, 1);

      lazy.validate('TEST');
      expect(callCount, 1); // Same after case folding

      lazy.validate('Other');
      expect(callCount, 2);
    });
  });

  group('Validate.lazy factory', () {
    test('creates lazy validator', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Validate.lazy(validator: validator);

      lazy.validate('test');
      lazy.validate('test');
      expect(callCount, 1);
    });

    test('accepts custom equals', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final lazy = Validate.lazy(
        validator: validator,
        equals: (a, b) => a.length == b.length,
      );

      lazy.validate('abc');
      expect(callCount, 1);

      lazy.validate('xyz'); // Same length
      expect(callCount, 1);

      lazy.validate('abcd'); // Different length
      expect(callCount, 2);
    });
  });
}

class _User {
  _User({required this.id, required this.name});
  final int id;
  final String name;
}
