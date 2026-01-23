import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('LazyFormix', () {
    test('defers validator creation until first validate', () {
      var factoryCalled = false;
      final lazy = LazyFormix<String, String>(() {
        factoryCalled = true;
        return PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        );
      });

      expect(factoryCalled, false);
      expect(lazy.isInstantiated, false);

      lazy.validate('test');

      expect(factoryCalled, true);
      expect(lazy.isInstantiated, true);
    });

    test('reuses same instance on subsequent calls', () {
      var factoryCallCount = 0;
      final lazy = LazyFormix<String, String>(() {
        factoryCallCount++;
        return PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        );
      });

      lazy.validate('first');
      lazy.validate('second');
      lazy.validate('third');

      expect(factoryCallCount, 1); // Factory only called once
    });

    test('validate delegates to inner validator', () {
      final lazy = LazyFormix<String, String>(
        () => FunctionRule<String, String>(
          validator: (value) =>
              value.isNotEmpty ? Valid(value) : const Invalid('empty'),
        ),
      );

      expect(lazy.validate('test'), const Valid<String, String>('test'));
      expect(lazy.validate(''), const Invalid<String, String>('empty'));
    });

    test('materialize eagerly creates instance', () {
      var factoryCalled = false;
      final lazy = LazyFormix<String, String>(() {
        factoryCalled = true;
        return PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        );
      });

      expect(factoryCalled, false);
      expect(lazy.isInstantiated, false);

      lazy.materialize();

      expect(factoryCalled, true);
      expect(lazy.isInstantiated, true);
    });

    test('reset allows factory to be called again', () {
      var factoryCallCount = 0;
      final lazy = LazyFormix<String, String>(() {
        factoryCallCount++;
        return PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        );
      });

      lazy.validate('test');
      expect(factoryCallCount, 1);

      lazy.reset();
      expect(lazy.isInstantiated, false);

      lazy.validate('test');
      expect(factoryCallCount, 2); // Factory called again
    });

    test('validator getter creates instance if needed', () {
      var factoryCalled = false;
      final lazy = LazyFormix<String, String>(() {
        factoryCalled = true;
        return PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        );
      });

      expect(factoryCalled, false);

      final _ = lazy.validator;

      expect(factoryCalled, true);
    });

    test('static Validate.lazy creates LazyFormix', () {
      final lazy = Validate.lazy<String, String>(
        () => PredicateRule<String, String>(
          predicate: (v) => v.isNotEmpty,
          error: 'empty',
        ),
      );

      expect(lazy, isA<LazyFormix<String, String>>());
      expect(lazy.isInstantiated, false);
    });
  });

  group('ConditionalLazyFormix', () {
    test('skips validation when condition is false', () {
      var validatorCalled = false;
      final conditional = ConditionalLazyFormix<String, String>(
        condition: (value) => value.startsWith('validate:'),
        factory: () {
          validatorCalled = true;
          return PredicateRule<String, String>(
            predicate: (v) => v.length > 15,
            error: 'too short',
          );
        },
      );

      // Condition not met - should return Valid without running validator
      final result = conditional.validate('skip this');
      expect(result, const Valid<String, String>('skip this'));
      expect(validatorCalled, false);
      expect(conditional.isInstantiated, false);
    });

    test('runs validation when condition is true', () {
      var validatorCalled = false;
      final conditional = ConditionalLazyFormix<String, String>(
        condition: (value) => value.startsWith('validate:'),
        factory: () {
          validatorCalled = true;
          return PredicateRule<String, String>(
            predicate: (v) => v.length > 15,
            error: 'too short',
          );
        },
      );

      // Condition met - should run validator
      final result = conditional.validate('validate:test');
      expect(result, const Invalid<String, String>('too short'));
      expect(validatorCalled, true);
      expect(conditional.isInstantiated, true);
    });

    test('reuses validator instance', () {
      var factoryCallCount = 0;
      final conditional = ConditionalLazyFormix<String, String>(
        condition: (value) => value.isNotEmpty,
        factory: () {
          factoryCallCount++;
          return PredicateRule<String, String>(
            predicate: (v) => v.length > 5,
            error: 'too short',
          );
        },
      );

      conditional.validate('a');
      conditional.validate('bb');
      conditional.validate('ccc');

      expect(factoryCallCount, 1);
    });

    test('reset discards validator instance', () {
      var factoryCallCount = 0;
      final conditional = ConditionalLazyFormix<String, String>(
        condition: (value) => value.isNotEmpty,
        factory: () {
          factoryCallCount++;
          return PredicateRule<String, String>(
            predicate: (v) => v.length > 5,
            error: 'too short',
          );
        },
      );

      conditional.validate('test');
      expect(factoryCallCount, 1);

      conditional.reset();
      expect(conditional.isInstantiated, false);

      conditional.validate('test');
      expect(factoryCallCount, 2);
    });
  });
}
