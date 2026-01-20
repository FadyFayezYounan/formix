import 'package:flutter_test/flutter_test.dart';
import 'package:formix_flutter/formix_flutter.dart';

void main() {
  group('toFieldValidator', () {
    test('returns null for valid input', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Required',
      );

      final fieldValidator = validator.toFieldValidator();
      expect(fieldValidator('hello'), isNull);
    });

    test('returns error string for invalid input', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Required',
      );

      final fieldValidator = validator.toFieldValidator();
      expect(fieldValidator(''), 'Required');
    });

    test('handles null with TreatAsEmpty policy', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Required',
      );

      final fieldValidator = validator.toFieldValidator(
        nullPolicy: NullPolicy.treatAsEmpty(),
      );
      expect(fieldValidator(null), 'Required');
    });

    test('handles null with TreatAsInvalid policy', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.contains('@'),
        error: 'Invalid email',
      );

      final fieldValidator = validator.toFieldValidator(
        nullPolicy: NullPolicy.invalid(error: 'Field is required'),
      );
      expect(fieldValidator(null), 'Field is required');
    });

    test('handles null with TransformNull policy', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'Required',
      );

      final fieldValidator = validator.toFieldValidator(
        nullPolicy: NullPolicy.transform(() => 'default'),
      );
      expect(fieldValidator(null), isNull); // 'default' is not empty
    });

    test('uses formatter for custom error types', () {
      final validator = PredicateRule<String, int>(
        predicate: (v) => v.isNotEmpty,
        error: 1,
      );

      final fieldValidator = validator.toFieldValidator(
        formatter: (error) => 'Error code: $error',
      );
      expect(fieldValidator(''), 'Error code: 1');
    });

    test('falls back to toString for non-String errors without formatter', () {
      final validator = PredicateRule<String, int>(
        predicate: (v) => v.isNotEmpty,
        error: 42,
      );

      final fieldValidator = validator.toFieldValidator();
      expect(fieldValidator(''), '42');
    });
  });

  group('toValidator', () {
    test('returns null for valid input', () {
      final validator = PredicateRule<int, String>(
        predicate: (v) => v > 0,
        error: 'Must be positive',
      );

      final fn = validator.toValidator();
      expect(fn(5), isNull);
    });

    test('returns error for invalid input', () {
      final validator = PredicateRule<int, String>(
        predicate: (v) => v > 0,
        error: 'Must be positive',
      );

      final fn = validator.toValidator();
      expect(fn(-1), 'Must be positive');
    });

    test('uses formatter', () {
      final validator = PredicateRule<int, int>(
        predicate: (v) => v > 0,
        error: 100,
      );

      final fn = validator.toValidator((e) => 'Error: $e');
      expect(fn(-1), 'Error: 100');
    });
  });

  group('Composition with Flutter', () {
    test('AllOf works with toFieldValidator', () {
      final validator = AllOf<String, String>([
        PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Required'),
        PredicateRule(predicate: (v) => v.contains('@'), error: 'Need @'),
      ]);

      final fieldValidator = validator.toFieldValidator();
      expect(fieldValidator(''), 'Required');
      expect(fieldValidator('test'), 'Need @');
      expect(fieldValidator('test@example.com'), isNull);
    });

    test('InvalidAll returns first error', () {
      final validator = AllOfCollect<String, String>([
        PredicateRule(predicate: (v) => v.isNotEmpty, error: 'Required'),
        PredicateRule(predicate: (v) => v.contains('@'), error: 'Need @'),
      ]);

      final fieldValidator = validator.toFieldValidator();
      // AllOfCollect collects all errors, but toFieldValidator shows first
      expect(fieldValidator(''), 'Required');
    });
  });
}
