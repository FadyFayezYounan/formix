import 'package:formix_validators/formix_validators.dart';
import 'package:test/test.dart';

void main() {
  group('NumberRules.min', () {
    test('passes when value >= min', () {
      final rule = NumberRules.min(10, error: 'Too small');
      expect(rule.validate(10).isValid, isTrue);
      expect(rule.validate(15).isValid, isTrue);
    });

    test('fails when value < min', () {
      final rule = NumberRules.min(10, error: 'Too small');
      expect(rule.validate(5).isInvalid, isTrue);
      expect(rule.validate(5).errorOrNull, 'Too small');
    });
  });

  group('NumberRules.max', () {
    test('passes when value <= max', () {
      final rule = NumberRules.max(100, error: 'Too big');
      expect(rule.validate(100).isValid, isTrue);
      expect(rule.validate(50).isValid, isTrue);
    });

    test('fails when value > max', () {
      final rule = NumberRules.max(100, error: 'Too big');
      expect(rule.validate(150).isInvalid, isTrue);
    });
  });

  group('NumberRules.range', () {
    test('passes when value in range', () {
      final rule = NumberRules.range(10, 100, error: 'Out of range');
      expect(rule.validate(10).isValid, isTrue);
      expect(rule.validate(50).isValid, isTrue);
      expect(rule.validate(100).isValid, isTrue);
    });

    test('fails when value out of range', () {
      final rule = NumberRules.range(10, 100, error: 'Out of range');
      expect(rule.validate(5).isInvalid, isTrue);
      expect(rule.validate(150).isInvalid, isTrue);
    });
  });

  group('NumberRules.greaterThan', () {
    test('passes when value > threshold', () {
      final rule = NumberRules.greaterThan(0, error: 'Must be positive');
      expect(rule.validate(1).isValid, isTrue);
    });

    test('fails when value <= threshold', () {
      final rule = NumberRules.greaterThan(0, error: 'Must be positive');
      expect(rule.validate(0).isInvalid, isTrue);
      expect(rule.validate(-1).isInvalid, isTrue);
    });
  });

  group('NumberRules.lessThan', () {
    test('passes when value < threshold', () {
      final rule = NumberRules.lessThan(100, error: 'Too big');
      expect(rule.validate(99).isValid, isTrue);
    });

    test('fails when value >= threshold', () {
      final rule = NumberRules.lessThan(100, error: 'Too big');
      expect(rule.validate(100).isInvalid, isTrue);
      expect(rule.validate(150).isInvalid, isTrue);
    });
  });

  group('NumberRules.positive', () {
    test('passes when positive', () {
      final rule = NumberRules.positive<int, String>(error: 'Not positive');
      expect(rule.validate(1).isValid, isTrue);
      expect(rule.validate(100).isValid, isTrue);
    });

    test('fails when not positive', () {
      final rule = NumberRules.positive<int, String>(error: 'Not positive');
      expect(rule.validate(0).isInvalid, isTrue);
      expect(rule.validate(-1).isInvalid, isTrue);
    });
  });

  group('NumberRules.nonNegative', () {
    test('passes when non-negative', () {
      final rule = NumberRules.nonNegative<int, String>(error: 'Negative');
      expect(rule.validate(0).isValid, isTrue);
      expect(rule.validate(100).isValid, isTrue);
    });

    test('fails when negative', () {
      final rule = NumberRules.nonNegative<int, String>(error: 'Negative');
      expect(rule.validate(-1).isInvalid, isTrue);
    });
  });

  group('NumberRules.negative', () {
    test('passes when negative', () {
      final rule = NumberRules.negative<int, String>(error: 'Not negative');
      expect(rule.validate(-1).isValid, isTrue);
    });

    test('fails when not negative', () {
      final rule = NumberRules.negative<int, String>(error: 'Not negative');
      expect(rule.validate(0).isInvalid, isTrue);
      expect(rule.validate(1).isInvalid, isTrue);
    });
  });

  group('NumberRules.equals', () {
    test('passes when equals', () {
      final rule = NumberRules.equals(42, error: 'Not 42');
      expect(rule.validate(42).isValid, isTrue);
    });

    test('fails when not equals', () {
      final rule = NumberRules.equals(42, error: 'Not 42');
      expect(rule.validate(41).isInvalid, isTrue);
    });
  });

  group('NumberRules.notEquals', () {
    test('passes when not equals', () {
      final rule = NumberRules.notEquals(0, error: 'Cannot be zero');
      expect(rule.validate(1).isValid, isTrue);
      expect(rule.validate(-1).isValid, isTrue);
    });

    test('fails when equals', () {
      final rule = NumberRules.notEquals(0, error: 'Cannot be zero');
      expect(rule.validate(0).isInvalid, isTrue);
    });
  });

  group('NumberRules.isInteger', () {
    test('passes for integers', () {
      final rule = NumberRules.isInteger(error: 'Must be integer');
      expect(rule.validate(42).isValid, isTrue);
      expect(rule.validate(42.0).isValid, isTrue);
    });

    test('fails for decimals', () {
      final rule = NumberRules.isInteger(error: 'Must be integer');
      expect(rule.validate(42.5).isInvalid, isTrue);
    });
  });

  group('NumberRules.isFinite', () {
    test('passes for finite numbers', () {
      final rule = NumberRules.isFinite<double, String>(error: 'Not finite');
      expect(rule.validate(42.0).isValid, isTrue);
    });

    test('fails for infinite', () {
      final rule = NumberRules.isFinite<double, String>(error: 'Not finite');
      expect(rule.validate(double.infinity).isInvalid, isTrue);
      expect(rule.validate(double.negativeInfinity).isInvalid, isTrue);
    });
  });

  group('NumberRules.divisibleBy', () {
    test('passes when divisible', () {
      final rule = NumberRules.divisibleBy(5, error: 'Not divisible');
      expect(rule.validate(10).isValid, isTrue);
      expect(rule.validate(25).isValid, isTrue);
    });

    test('fails when not divisible', () {
      final rule = NumberRules.divisibleBy(5, error: 'Not divisible');
      expect(rule.validate(7).isInvalid, isTrue);
    });
  });

  group('NumberRules.even', () {
    test('passes for even numbers', () {
      final rule = NumberRules.even(error: 'Must be even');
      expect(rule.validate(2).isValid, isTrue);
      expect(rule.validate(0).isValid, isTrue);
    });

    test('fails for odd numbers', () {
      final rule = NumberRules.even(error: 'Must be even');
      expect(rule.validate(3).isInvalid, isTrue);
    });
  });

  group('NumberRules.odd', () {
    test('passes for odd numbers', () {
      final rule = NumberRules.odd(error: 'Must be odd');
      expect(rule.validate(3).isValid, isTrue);
    });

    test('fails for even numbers', () {
      final rule = NumberRules.odd(error: 'Must be odd');
      expect(rule.validate(2).isInvalid, isTrue);
    });
  });

  group('Composition', () {
    test('number rules compose correctly', () {
      final ageValidator = Validate.all<int, String>([
        NumberRules.nonNegative(error: 'Cannot be negative'),
        NumberRules.max(150, error: 'Too old'),
      ]);

      expect(ageValidator.validate(25).isValid, isTrue);
      expect(ageValidator.validate(-1).errorOrNull, 'Cannot be negative');
      expect(ageValidator.validate(200).errorOrNull, 'Too old');
    });

    test('works with double', () {
      final priceValidator = Validate.all<double, String>([
        NumberRules.positive(error: 'Must be positive'),
        NumberRules.max(1000000.0, error: 'Price too high'),
      ]);

      expect(priceValidator.validate(99.99).isValid, isTrue);
      expect(priceValidator.validate(0.0).isInvalid, isTrue);
    });
  });
}
