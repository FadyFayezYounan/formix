import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('CachedFormix', () {
    test('runs validation on first call', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return value.isNotEmpty ? Valid(value) : const Invalid('empty');
        },
      );

      final cached = CachedFormix(validator);

      expect(cached.validate('test'), const Valid<String, String>('test'));
      expect(callCount, 1);
    });

    test('returns cached result when value unchanged', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = CachedFormix(validator);

      cached.validate('test');
      expect(callCount, 1);

      cached.validate('test');
      expect(callCount, 1); // Still 1 - cached!

      cached.validate('test');
      expect(callCount, 1); // Still 1 - cached!
    });

    test('recomputes when value changes', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = CachedFormix(validator);

      cached.validate('first');
      expect(callCount, 1);

      cached.validate('second');
      expect(callCount, 2);

      cached.validate('third');
      expect(callCount, 3);
    });

    test('invalidate forces recomputation', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = CachedFormix(validator);

      cached.validate('test');
      expect(callCount, 1);

      cached.validate('test');
      expect(callCount, 1); // Cached

      cached.invalidate();

      cached.validate('test');
      expect(callCount, 2); // Recomputed after invalidate
    });

    test('hasCachedResult reflects state', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = CachedFormix(validator);

      expect(cached.hasCachedResult, false);

      cached.validate('test');
      expect(cached.hasCachedResult, true);

      cached.invalidate();
      expect(cached.hasCachedResult, false);
    });

    test('lastValue returns the last validated value', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = CachedFormix(validator);

      expect(cached.lastValue, null);

      cached.validate('first');
      expect(cached.lastValue, 'first');

      cached.validate('second');
      expect(cached.lastValue, 'second');
    });

    test('cachedResult returns the last result', () {
      final validator = FunctionRule<String, String>(
        validator: (value) =>
            value.isNotEmpty ? Valid(value) : const Invalid('empty'),
      );

      final cached = CachedFormix(validator);

      expect(cached.cachedResult, null);

      cached.validate('test');
      expect(cached.cachedResult, const Valid<String, String>('test'));

      cached.validate('');
      expect(cached.cachedResult, const Invalid<String, String>('empty'));
    });

    test('handles list values with deep equality', () {
      var callCount = 0;
      final validator = FunctionRule<List<int>, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = CachedFormix(validator);

      cached.validate([1, 2, 3]);
      expect(callCount, 1);

      // Same content but different instance
      cached.validate([1, 2, 3]);
      expect(callCount, 1); // Should use cached result

      cached.validate([1, 2, 4]);
      expect(callCount, 2); // Different content
    });

    test('handles map values with deep equality', () {
      var callCount = 0;
      final validator = FunctionRule<Map<String, int>, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = CachedFormix(validator);

      cached.validate({'a': 1, 'b': 2});
      expect(callCount, 1);

      // Same content but different instance
      cached.validate({'a': 1, 'b': 2});
      expect(callCount, 1); // Should use cached result

      cached.validate({'a': 1, 'c': 3});
      expect(callCount, 2); // Different content
    });

    test('extension method .cached() creates CachedFormix', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = validator.cached();

      expect(cached, isA<CachedFormix<String, String>>());
      expect(cached.inner, same(validator));
    });
  });
}
