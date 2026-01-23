import 'dart:math';
import 'package:formix_core/formix_core.dart';

/// Runs a validator against multiple test cases.
///
/// ## Example
///
/// ```dart
/// testValidator(
///   emailValidator,
///   validCases: ['test@example.com', 'user@domain.org'],
///   invalidCases: ['invalid', '@missing.user', 'no-at-sign.com'],
/// );
/// ```
void testValidator<T, E>(
  Formix<T, E> validator, {
  List<T> validCases = const [],
  List<T> invalidCases = const [],
  void Function(T value, ValidationResult<T, E> result)? onValid,
  void Function(T value, ValidationResult<T, E> result)? onInvalid,
}) {
  for (final value in validCases) {
    final result = validator.validate(value);
    if (result.isInvalid) {
      throw TestFailure(
        'Expected $value to be valid, but got errors: ${result.errors}',
      );
    }
    onValid?.call(value, result);
  }

  for (final value in invalidCases) {
    final result = validator.validate(value);
    if (result.isValid) {
      throw TestFailure(
        'Expected $value to be invalid, but was valid',
      );
    }
    onInvalid?.call(value, result);
  }
}

/// A simple test failure exception.
class TestFailure implements Exception {
  final String message;
  TestFailure(this.message);

  @override
  String toString() => 'TestFailure: $message';
}

/// Generates random strings for fuzz testing.
class StringGenerator {
  final Random _random;

  /// Creates a string generator with an optional seed.
  StringGenerator([int? seed]) : _random = Random(seed);

  /// Generates a random string of the given length.
  String generate(int length) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return String.fromCharCodes(
      List.generate(
        length,
        (_) => chars.codeUnitAt(_random.nextInt(chars.length)),
      ),
    );
  }

  /// Generates a random email-like string.
  String generateEmail() {
    final user = generate(_random.nextInt(10) + 1);
    final domain = generate(_random.nextInt(10) + 1);
    final tld = generate(_random.nextInt(3) + 2);
    return '$user@$domain.$tld';
  }

  /// Generates an invalid email string.
  String generateInvalidEmail() {
    final variants = [
      generate(10), // no @
      '@${generate(5)}.com', // no user
      '${generate(5)}@', // no domain
      '${generate(5)}@.com', // empty domain
      '${generate(5)}@${generate(5)}', // no tld
      '', // empty
      ' ', // whitespace
    ];
    return variants[_random.nextInt(variants.length)];
  }
}

/// Generates random numbers for fuzz testing.
class NumberGenerator {
  final Random _random;

  /// Creates a number generator with an optional seed.
  NumberGenerator([int? seed]) : _random = Random(seed);

  /// Generates a random integer within the given range.
  int generateInt({int min = 0, int max = 100}) {
    return min + _random.nextInt(max - min + 1);
  }

  /// Generates a random double within the given range.
  double generateDouble({double min = 0, double max = 100}) {
    return min + _random.nextDouble() * (max - min);
  }

  /// Generates a list of random integers.
  List<int> generateIntList(int count, {int min = 0, int max = 100}) {
    return List.generate(count, (_) => generateInt(min: min, max: max));
  }
}

/// Runs fuzz testing on a validator.
///
/// ## Example
///
/// ```dart
/// fuzzTest(
///   emailValidator,
///   generator: () => StringGenerator().generateEmail(),
///   iterations: 1000,
/// );
/// ```
void fuzzTest<T, E>(
  Formix<T, E> validator, {
  required T Function() generator,
  int iterations = 100,
  bool expectValid = true,
  void Function(T value, ValidationResult<T, E> result)? onResult,
}) {
  for (var i = 0; i < iterations; i++) {
    final value = generator();
    final result = validator.validate(value);

    if (expectValid && result.isInvalid) {
      throw TestFailure(
        'Fuzz iteration $i: Expected $value to be valid, but got errors: ${result.errors}',
      );
    }

    if (!expectValid && result.isValid) {
      throw TestFailure(
        'Fuzz iteration $i: Expected $value to be invalid, but was valid',
      );
    }

    onResult?.call(value, result);
  }
}
