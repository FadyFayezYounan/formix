import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('LruCacheStrategy', () {
    test('caches and retrieves values', () {
      final strategy = LruCacheStrategy<String, String>(maxSize: 10);

      expect(strategy.get('key'), isNull);

      strategy.put('key', const Valid('value'));
      expect(strategy.get('key'), const Valid<String, String>('value'));
    });

    test('evicts least recently used when at max size', () {
      final strategy = LruCacheStrategy<String, String>(maxSize: 3);

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.put('c', const Valid('3'));

      expect(strategy.size, 3);

      // Access 'a' to make it recently used
      strategy.get('a');

      // Add new entry, should evict 'b' (least recently used)
      strategy.put('d', const Valid('4'));

      expect(strategy.size, 3);
      expect(strategy.get('a'), isNotNull);
      expect(strategy.get('b'), isNull); // Evicted
      expect(strategy.get('c'), isNotNull);
      expect(strategy.get('d'), isNotNull);
    });

    test('invalidate removes specific entry', () {
      final strategy = LruCacheStrategy<String, String>(maxSize: 10);

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));

      strategy.invalidate('a');

      expect(strategy.get('a'), isNull);
      expect(strategy.get('b'), isNotNull);
    });

    test('clear removes all entries', () {
      final strategy = LruCacheStrategy<String, String>(maxSize: 10);

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));

      strategy.clear();

      expect(strategy.size, 0);
      expect(strategy.get('a'), isNull);
      expect(strategy.get('b'), isNull);
    });

    test('updating existing key does not increase size', () {
      final strategy = LruCacheStrategy<String, String>(maxSize: 3);

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.put('a', const Valid('updated'));

      expect(strategy.size, 2);
      expect(strategy.get('a'), const Valid<String, String>('updated'));
    });
  });

  group('TtlCacheStrategy', () {
    test('caches and retrieves values before expiration', () {
      final strategy = TtlCacheStrategy<String, String>(
        ttl: const Duration(hours: 1),
      );

      strategy.put('key', const Valid('value'));
      expect(strategy.get('key'), const Valid<String, String>('value'));
    });

    test('returns null for expired entries', () async {
      final strategy = TtlCacheStrategy<String, String>(
        ttl: const Duration(milliseconds: 50),
      );

      strategy.put('key', const Valid('value'));
      expect(strategy.get('key'), isNotNull);

      // Wait for expiration
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(strategy.get('key'), isNull);
    });

    test('respects max size when set', () {
      final strategy = TtlCacheStrategy<String, String>(
        ttl: const Duration(hours: 1),
        maxSize: 2,
      );

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.put('c', const Valid('3'));

      // One entry should have been evicted
      expect(strategy.size, 2);
    });

    test('invalidate removes specific entry', () {
      final strategy = TtlCacheStrategy<String, String>(
        ttl: const Duration(hours: 1),
      );

      strategy.put('a', const Valid('1'));
      strategy.invalidate('a');

      expect(strategy.get('a'), isNull);
    });

    test('clear removes all entries', () {
      final strategy = TtlCacheStrategy<String, String>(
        ttl: const Duration(hours: 1),
      );

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.clear();

      expect(strategy.size, 0);
    });
  });

  group('ManualCacheStrategy', () {
    test('caches values indefinitely', () {
      final strategy = ManualCacheStrategy<String, String>();

      strategy.put('key', const Valid('value'));
      expect(strategy.get('key'), const Valid<String, String>('value'));
    });

    test('respects max size when set', () {
      final strategy = ManualCacheStrategy<String, String>(maxSize: 2);

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.put('c', const Valid('3'));

      expect(strategy.size, 2);
    });

    test('invalidate removes specific entry', () {
      final strategy = ManualCacheStrategy<String, String>();

      strategy.put('a', const Valid('1'));
      strategy.invalidate('a');

      expect(strategy.get('a'), isNull);
    });

    test('clear removes all entries', () {
      final strategy = ManualCacheStrategy<String, String>();

      strategy.put('a', const Valid('1'));
      strategy.put('b', const Valid('2'));
      strategy.clear();

      expect(strategy.size, 0);
    });
  });

  group('Cached', () {
    test('caches validation results', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return value.isNotEmpty ? Valid(value) : const Invalid('empty');
        },
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
      );

      // First call runs validation
      expect(cached.validate('test'), const Valid<String, String>('test'));
      expect(callCount, 1);

      // Second call uses cache
      expect(cached.validate('test'), const Valid<String, String>('test'));
      expect(callCount, 1); // Still 1

      // Different value runs validation
      expect(cached.validate('other'), const Valid<String, String>('other'));
      expect(callCount, 2);
    });

    test('caches Invalid results too', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return value.isNotEmpty ? Valid(value) : const Invalid('empty');
        },
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
      );

      expect(cached.validate(''), const Invalid<String, String>('empty'));
      expect(callCount, 1);

      expect(cached.validate(''), const Invalid<String, String>('empty'));
      expect(callCount, 1); // Cache hit
    });

    test('invalidate removes cached result', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
      );

      cached.validate('test');
      expect(callCount, 1);

      cached.invalidate('test');

      cached.validate('test');
      expect(callCount, 2); // Validation ran again
    });

    test('clearCache removes all cached results', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
      );

      cached.validate('a');
      cached.validate('b');
      expect(callCount, 2);

      cached.clearCache();
      expect(cached.cacheSize, 0);

      cached.validate('a');
      cached.validate('b');
      expect(callCount, 4); // Both ran again
    });

    test('keyExtractor customizes cache key', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
        keyExtractor: (value) => value.toLowerCase(),
      );

      cached.validate('Test');
      expect(callCount, 1);

      // Different case but same key after extraction
      cached.validate('TEST');
      expect(callCount, 1); // Cache hit
    });

    test('cacheSize returns current cache size', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = Cached<String, String>(
        validator: validator,
        strategy: LruCacheStrategy(maxSize: 10),
      );

      expect(cached.cacheSize, 0);

      cached.validate('a');
      expect(cached.cacheSize, 1);

      cached.validate('b');
      expect(cached.cacheSize, 2);
    });
  });

  group('Cached extension', () {
    test('.cached() creates LRU cache by default', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = validator.cached();

      cached.validate('test');
      cached.validate('test');
      expect(callCount, 1);
    });

    test('.cached(ttl:) creates TTL cache', () async {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = validator.cached(ttl: const Duration(milliseconds: 50));

      cached.validate('test');
      expect(callCount, 1);

      await Future<void>.delayed(const Duration(milliseconds: 100));

      cached.validate('test');
      expect(callCount, 2); // TTL expired
    });

    test('.cached(maxSize:) limits cache size', () {
      final validator = PredicateRule<String, String>(
        predicate: (v) => v.isNotEmpty,
        error: 'empty',
      );

      final cached = validator.cached(maxSize: 2);

      cached.validate('a');
      cached.validate('b');
      cached.validate('c');

      expect(cached.cacheSize, 2);
    });
  });

  group('Validate.cached factory', () {
    test('creates cached validator', () {
      var callCount = 0;
      final validator = FunctionRule<String, String>(
        validator: (value) {
          callCount++;
          return Valid(value);
        },
      );

      final cached = Validate.cached(validator: validator);

      cached.validate('test');
      cached.validate('test');
      expect(callCount, 1);
    });
  });
}
