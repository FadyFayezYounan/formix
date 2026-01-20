import 'package:formix_async/formix_async.dart';
import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  test('DedupedAsyncFormix returns the same in-flight future', () async {
    var calls = 0;
    final validator = AsyncFunctionRule<String, String>(
      validator: (value, token) async {
        calls += 1;
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Valid(value);
      },
    ).dedupe();

    final first = validator.validateAsync('same');
    final second = validator.validateAsync('same');

    expect(identical(first, second), isTrue);
    expect((await first).valueOrNull, 'same');
    expect(calls, 1);
  });

  test('DebouncedAsyncFormix cancels superseded calls', () async {
    final validator = AsyncFunctionRule<String, String>(
      validator: (value, token) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Valid(value);
      },
    ).debounce(const Duration(milliseconds: 30));

    final first = validator.validateAsync('a');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = validator.validateAsync('b');

    await expectLater(first, throwsA(isA<ValidationCancelledException>()));
    expect((await second).valueOrNull, 'b');
  });
}
