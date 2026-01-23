import 'package:formix_core/formix_core.dart';
import 'package:matcher/matcher.dart';

/// Matcher that checks if a [ValidationResult] is valid.
///
/// ## Example
///
/// ```dart
/// expect(validator.validate('test@example.com'), isValid());
/// ```
Matcher isValid() => _IsValidMatcher();

/// Matcher that checks if a [ValidationResult] is invalid.
///
/// ## Example
///
/// ```dart
/// expect(validator.validate('invalid'), isInvalid());
/// ```
Matcher isInvalid() => _IsInvalidMatcher();

/// Matcher that checks if a [ValidationResult] has a specific error.
///
/// ## Example
///
/// ```dart
/// expect(validator.validate('invalid'), hasError('Invalid email'));
/// ```
Matcher hasError(dynamic error) => _HasErrorMatcher(error);

/// Matcher that checks if a [ValidationResult] has errors matching a predicate.
///
/// ## Example
///
/// ```dart
/// expect(
///   validator.validate('invalid'),
///   hasErrorWhere((error) => error.contains('email')),
/// );
/// ```
Matcher hasErrorWhere<E>(bool Function(E error) predicate) =>
    _HasErrorWhereMatcher(predicate);

/// Matcher that checks if a [ValidationResult] has exactly [count] errors.
///
/// ## Example
///
/// ```dart
/// expect(validator.validate('invalid'), hasErrorCount(2));
/// ```
Matcher hasErrorCount(int count) => _HasErrorCountMatcher(count);

/// Matcher that checks if a [ValidationResult] has a valid value.
///
/// ## Example
///
/// ```dart
/// expect(validator.validate('test'), hasValidValue('test'));
/// ```
Matcher hasValidValue(dynamic value) => _HasValidValueMatcher(value);

// Implementation classes

class _IsValidMatcher extends Matcher {
  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult) {
      return item.isValid;
    }
    return false;
  }

  @override
  Description describe(Description description) =>
      description.add('a valid ValidationResult');

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      return mismatchDescription
          .add('was invalid with errors: ')
          .addDescriptionOf(item.errors);
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}

class _IsInvalidMatcher extends Matcher {
  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult) {
      return item.isInvalid;
    }
    return false;
  }

  @override
  Description describe(Description description) =>
      description.add('an invalid ValidationResult');

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      return mismatchDescription
          .add('was valid with value: ')
          .addDescriptionOf(item.valueOrNull);
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}

class _HasErrorMatcher extends Matcher {
  final dynamic expectedError;

  _HasErrorMatcher(this.expectedError);

  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult) {
      return item.errors.contains(expectedError);
    }
    return false;
  }

  @override
  Description describe(Description description) => description
      .add('a ValidationResult with error ')
      .addDescriptionOf(expectedError);

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      if (item.isValid) {
        return mismatchDescription.add('was valid');
      }
      return mismatchDescription
          .add('had errors: ')
          .addDescriptionOf(item.errors);
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}

class _HasErrorWhereMatcher<E> extends Matcher {
  final bool Function(E) predicate;

  _HasErrorWhereMatcher(this.predicate);

  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult<dynamic, E>) {
      return item.errors.any(predicate);
    }
    return false;
  }

  @override
  Description describe(Description description) =>
      description.add('a ValidationResult with an error matching predicate');

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      if (item.isValid) {
        return mismatchDescription.add('was valid');
      }
      return mismatchDescription
          .add('no errors matched predicate. Errors: ')
          .addDescriptionOf(item.errors);
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}

class _HasErrorCountMatcher extends Matcher {
  final int expectedCount;

  _HasErrorCountMatcher(this.expectedCount);

  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult) {
      return item.errors.length == expectedCount;
    }
    return false;
  }

  @override
  Description describe(Description description) =>
      description.add('a ValidationResult with $expectedCount error(s)');

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      return mismatchDescription.add('had ${item.errors.length} error(s)');
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}

class _HasValidValueMatcher extends Matcher {
  final dynamic expectedValue;

  _HasValidValueMatcher(this.expectedValue);

  @override
  bool matches(Object? item, Map matchState) {
    if (item is ValidationResult) {
      return item.isValid && item.valueOrNull == expectedValue;
    }
    return false;
  }

  @override
  Description describe(Description description) => description
      .add('a valid ValidationResult with value ')
      .addDescriptionOf(expectedValue);

  @override
  Description describeMismatch(
    Object? item,
    Description mismatchDescription,
    Map matchState,
    bool verbose,
  ) {
    if (item is ValidationResult) {
      if (item.isInvalid) {
        return mismatchDescription.add('was invalid');
      }
      return mismatchDescription
          .add('had value: ')
          .addDescriptionOf(item.valueOrNull);
    }
    return mismatchDescription.add('was not a ValidationResult');
  }
}
