import 'package:formix_validators/formix_validators.dart';
import 'package:test/test.dart';

void main() {
  group('CollectionRules.minLength', () {
    final rule = CollectionRules.minLength<String, String>(2, error: 'Too few');

    test('passes when length >= min', () {
      expect(rule.validate(['a', 'b']).isValid, isTrue);
      expect(rule.validate(['a', 'b', 'c']).isValid, isTrue);
    });

    test('fails when length < min', () {
      expect(rule.validate(['a']).isInvalid, isTrue);
      expect(rule.validate([]).isInvalid, isTrue);
    });
  });

  group('CollectionRules.maxLength', () {
    final rule = CollectionRules.maxLength<String, String>(3, error: 'Too many');

    test('passes when length <= max', () {
      expect(rule.validate(['a']).isValid, isTrue);
      expect(rule.validate(['a', 'b', 'c']).isValid, isTrue);
    });

    test('fails when length > max', () {
      expect(rule.validate(['a', 'b', 'c', 'd']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.lengthRange', () {
    final rule = CollectionRules.lengthRange<String, String>(1, 3, error: 'Out of range');

    test('passes when length in range', () {
      expect(rule.validate(['a']).isValid, isTrue);
      expect(rule.validate(['a', 'b', 'c']).isValid, isTrue);
    });

    test('fails when length out of range', () {
      expect(rule.validate([]).isInvalid, isTrue);
      expect(rule.validate(['a', 'b', 'c', 'd']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.notEmpty', () {
    final rule = CollectionRules.notEmpty<String, String>(error: 'Empty');

    test('passes for non-empty collections', () {
      expect(rule.validate(['a']).isValid, isTrue);
    });

    test('fails for empty collections', () {
      expect(rule.validate([]).isInvalid, isTrue);
    });
  });

  group('CollectionRules.unique', () {
    final rule = CollectionRules.unique<String, String>(error: 'Duplicates');

    test('passes for unique items', () {
      expect(rule.validate(['a', 'b', 'c']).isValid, isTrue);
    });

    test('fails for duplicate items', () {
      expect(rule.validate(['a', 'b', 'a']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.uniqueBy', () {
    final rule = CollectionRules.uniqueBy<Map<String, dynamic>, String, String>(
      (item) => item['email'] as String,
      error: 'Duplicate emails',
    );

    test('passes for unique values', () {
      expect(rule.validate([
        {'email': 'a@test.com'},
        {'email': 'b@test.com'},
      ]).isValid, isTrue);
    });

    test('fails for duplicate values', () {
      expect(rule.validate([
        {'email': 'a@test.com'},
        {'email': 'a@test.com'},
      ]).isInvalid, isTrue);
    });
  });

  group('CollectionRules.contains', () {
    final rule = CollectionRules.contains('admin', error: 'Need admin');

    test('passes when contains item', () {
      expect(rule.validate(['user', 'admin']).isValid, isTrue);
    });

    test('fails when does not contain item', () {
      expect(rule.validate(['user', 'guest']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.notContains', () {
    final rule = CollectionRules.notContains('banned', error: 'Banned not allowed');

    test('passes when does not contain item', () {
      expect(rule.validate(['user', 'admin']).isValid, isTrue);
    });

    test('fails when contains item', () {
      expect(rule.validate(['user', 'banned']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.all', () {
    final rule = CollectionRules.all<String, String>(
      (item) => item.length >= 3,
      error: 'All items must be 3+ chars',
    );

    test('passes when all match', () {
      expect(rule.validate(['abc', 'defg', 'hijkl']).isValid, isTrue);
    });

    test('fails when any does not match', () {
      expect(rule.validate(['ab', 'defg']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.any', () {
    final rule = CollectionRules.any<String, String>(
      (item) => item == 'admin',
      error: 'Need admin role',
    );

    test('passes when any matches', () {
      expect(rule.validate(['user', 'admin']).isValid, isTrue);
    });

    test('fails when none match', () {
      expect(rule.validate(['user', 'guest']).isInvalid, isTrue);
    });
  });

  group('CollectionRules.none', () {
    final rule = CollectionRules.none<String, String>(
      (item) => item.isEmpty,
      error: 'No empty items',
    );

    test('passes when none match', () {
      expect(rule.validate(['a', 'b', 'c']).isValid, isTrue);
    });

    test('fails when any matches', () {
      expect(rule.validate(['a', '', 'c']).isInvalid, isTrue);
    });
  });

  group('MapRules.hasKey', () {
    final rule = MapRules.hasKey<String, dynamic, String>('id', error: 'Missing id');

    test('passes when has key', () {
      expect(rule.validate({'id': 1, 'name': 'test'}).isValid, isTrue);
    });

    test('fails when missing key', () {
      expect(rule.validate({'name': 'test'}).isInvalid, isTrue);
    });
  });

  group('MapRules.hasKeys', () {
    final rule = MapRules.hasKeys<String, dynamic, String>(
      ['id', 'name'],
      error: 'Missing keys',
    );

    test('passes when has all keys', () {
      expect(rule.validate({'id': 1, 'name': 'test'}).isValid, isTrue);
    });

    test('fails when missing any key', () {
      expect(rule.validate({'id': 1}).isInvalid, isTrue);
    });
  });

  group('MapRules.notEmpty', () {
    final rule = MapRules.notEmpty<String, dynamic, String>(error: 'Empty');

    test('passes for non-empty map', () {
      expect(rule.validate({'key': 'value'}).isValid, isTrue);
    });

    test('fails for empty map', () {
      expect(rule.validate({}).isInvalid, isTrue);
    });
  });

  group('MapRules.minSize', () {
    final rule = MapRules.minSize<String, dynamic, String>(2, error: 'Too few');

    test('passes when size >= min', () {
      expect(rule.validate({'a': 1, 'b': 2}).isValid, isTrue);
    });

    test('fails when size < min', () {
      expect(rule.validate({'a': 1}).isInvalid, isTrue);
    });
  });

  group('MapRules.maxSize', () {
    final rule = MapRules.maxSize<String, dynamic, String>(2, error: 'Too many');

    test('passes when size <= max', () {
      expect(rule.validate({'a': 1, 'b': 2}).isValid, isTrue);
    });

    test('fails when size > max', () {
      expect(rule.validate({'a': 1, 'b': 2, 'c': 3}).isInvalid, isTrue);
    });
  });

  group('Composition', () {
    test('collection rules compose correctly', () {
      final tagsValidator = Validate.all<Iterable<String>, String>([
        CollectionRules.minLength(1, error: 'At least one tag'),
        CollectionRules.maxLength(5, error: 'Max 5 tags'),
        CollectionRules.unique(error: 'No duplicates'),
      ]);

      expect(tagsValidator.validate(['tag1', 'tag2']).isValid, isTrue);
      expect(tagsValidator.validate([]).errorOrNull, 'At least one tag');
      expect(tagsValidator.validate(['a', 'b', 'c', 'd', 'e', 'f']).errorOrNull, 'Max 5 tags');
      expect(tagsValidator.validate(['tag1', 'tag1']).errorOrNull, 'No duplicates');
    });
  });
}
