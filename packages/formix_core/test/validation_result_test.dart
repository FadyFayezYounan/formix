import 'package:formix_core/formix_core.dart';
import 'package:test/test.dart';

void main() {
  group('ValidationResult Pattern Matching', () {
    group('when', () {
      test('Valid executes valid callback', () {
        const result = Valid<String, String>('success');
        final value = result.when(
          valid: (v) => 'Valid: $v',
          invalid: (e) => 'Invalid: $e',
          invalidAll: (l) => 'InvalidAll: $l',
        );
        expect(value, 'Valid: success');
      });

      test('Invalid executes invalid callback', () {
        const result = Invalid<String, String>('error');
        final value = result.when(
          valid: (v) => 'Valid: $v',
          invalid: (e) => 'Invalid: $e',
          invalidAll: (l) => 'InvalidAll: $l',
        );
        expect(value, 'Invalid: error');
      });

      test('InvalidAll executes invalidAll callback', () {
        const result = InvalidAll<String, String>(['error1', 'error2']);
        final value = result.when(
          valid: (v) => 'Valid: $v',
          invalid: (e) => 'Invalid: $e',
          invalidAll: (l) => 'InvalidAll: $l',
        );
        expect(value, 'InvalidAll: [error1, error2]');
      });
    });

    group('maybeWhen', () {
      test('Valid executes valid callback if provided', () {
        const result = Valid<String, String>('success');
        final value = result.maybeWhen(
          valid: (v) => 'Valid: $v',
          orElse: () => 'Else',
        );
        expect(value, 'Valid: success');
      });

      test('Valid executes orElse if valid callback missing', () {
        const result = Valid<String, String>('success');
        final value = result.maybeWhen(
          invalid: (e) => 'Invalid: $e',
          orElse: () => 'Else',
        );
        expect(value, 'Else');
      });

      test('Invalid executes invalid callback if provided', () {
        const result = Invalid<String, String>('error');
        final value = result.maybeWhen(
          invalid: (e) => 'Invalid: $e',
          orElse: () => 'Else',
        );
        expect(value, 'Invalid: error');
      });

      test('Invalid executes orElse if invalid callback missing', () {
        const result = Invalid<String, String>('error');
        final value = result.maybeWhen(
          valid: (v) => 'Valid: $v',
          orElse: () => 'Else',
        );
        expect(value, 'Else');
      });

      test('InvalidAll executes invalidAll callback if provided', () {
        const result = InvalidAll<String, String>(['error']);
        final value = result.maybeWhen(
          invalidAll: (l) => 'InvalidAll: $l',
          orElse: () => 'Else',
        );
        expect(value, 'InvalidAll: [error]');
      });

      test('InvalidAll executes orElse if invalidAll callback missing', () {
        const result = InvalidAll<String, String>(['error']);
        final value = result.maybeWhen(
          valid: (v) => 'Valid: $v',
          orElse: () => 'Else',
        );
        expect(value, 'Else');
      });
    });
  });
}
