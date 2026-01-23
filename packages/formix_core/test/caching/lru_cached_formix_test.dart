import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('LruCachedFormix', () {
    test('caches validation results', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = LruCachedFormix(validator, maxSize: 10);

      cached.validate('a');
      expect(callCount, 1);

      cached.validate('b');
      expect(callCount, 2);

      // Cache hits
      cached.validate('a');
      expect(callCount, 2); // No new call

      cached.validate('b');
      expect(callCount, 2); // No new call
    });

    test('evicts least recently used when at capacity', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = LruCachedFormix(validator, maxSize: 3);

      cached.validate('a');
      cached.validate('b');
      cached.validate('c');
      expect(callCount, 3);
      expect(cached.size, 3);

      // Access 'a' to make it recently used
      cached.validate('a'); // Cache hit
      expect(callCount, 3);

      // Add 'd', should evict 'b' (least recently used)
      cached.validate('d');
      expect(callCount, 4);
      expect(cached.size, 3);

      // 'a', 'c', 'd' should be cached
      expect(cached.containsKey('a'), true);
      expect(cached.containsKey('b'), false); // Evicted
      expect(cached.containsKey('c'), true);
      expect(cached.containsKey('d'), true);
    });

    test('clear removes all entries', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = LruCachedFormix(validator, maxSize: 10);

      cached.validate('a');
      cached.validate('b');
      cached.validate('c');
      expect(cached.size, 3);

      cached.clear();
      expect(cached.size, 0);
    });

    test('remove removes specific entry', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = LruCachedFormix(validator, maxSize: 10);

      cached.validate('a');
      cached.validate('b');

      expect(cached.remove('a'), true);
      expect(cached.remove('a'), false); // Already removed
      expect(cached.containsKey('a'), false);
      expect(cached.containsKey('b'), true);
    });

    test('peek returns result without updating access order', () {
      final validator = FunctionRule<String, String>(
        validator: (value) => Valid(value),
      );

      final cached = LruCachedFormix(validator, maxSize: 3);

      cached.validate('a');
      cached.validate('b');
      cached.validate('c');

      // Peek at 'a' without updating access order
      expect(cached.peek('a'), const Valid<String, String>('a'));

      // Add 'd', should evict 'a' (still least recently used because peek doesn't update order)
      cached.validate('d');
      expect(cached.containsKey('a'), false);
    });

    test('cachedValues returns values in access order', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = LruCachedFormix(validator, maxSize: 10);

      cached.validate('a');
      cached.validate('b');
      cached.validate('c');
      cached.validate('a'); // Move 'a' to end

      expect(cached.cachedValues, ['b', 'c', 'a']);
    });

    test('maxSize and size properties', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = LruCachedFormix(validator, maxSize: 5);

      expect(cached.maxSize, 5);
      expect(cached.size, 0);

      cached.validate('a');
      expect(cached.size, 1);

      cached.validate('b');
      cached.validate('c');
      expect(cached.size, 3);
    });

    test('extension method .lruCached() creates LruCachedFormix', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = validator.lruCached(maxSize: 20);

      expect(cached, isA<LruCachedFormix<String, String>>());
      expect(cached.inner, same(validator));
      expect(cached.maxSize, 20);
    });

    test('default maxSize is 10', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = validator.lruCached();
      expect(cached.maxSize, 10);
    });
  });
}
