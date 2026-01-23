import 'package:formix_core/formix_core.dart';

/// A mock validator for testing purposes.
///
/// Allows you to define which values should be valid or invalid.
///
/// ## Example
///
/// ```dart
/// final mockValidator = MockValidator<String, String>()
///   ..whenValid(['valid@email.com', 'test@example.com'])
///   ..whenInvalid(['invalid'], error: 'Invalid email')
///   ..whenInvalid([''], error: 'Required');
///
/// expect(mockValidator.validate('valid@email.com'), isValid());
/// expect(mockValidator.validate('invalid'), hasError('Invalid email'));
/// expect(mockValidator.validate('unknown'), hasError('Unknown value'));
/// ```
class MockValidator<T, E> extends Formix<T, E> {
  final Set<T> _validValues = {};
  final Map<T, E> _invalidValues = {};
  E? _defaultError;

  /// Sets the default error to return for values not explicitly configured.
  MockValidator<T, E> withDefaultError(E error) {
    _defaultError = error;
    return this;
  }

  /// Configures values that should be valid.
  MockValidator<T, E> whenValid(Iterable<T> values) {
    _validValues.addAll(values);
    return this;
  }

  /// Configures a value that should be invalid with the given error.
  MockValidator<T, E> whenInvalid(T value, {required E error}) {
    _invalidValues[value] = error;
    return this;
  }

  /// Configures multiple values that should be invalid with the same error.
  MockValidator<T, E> whenInvalidAll(Iterable<T> values, {required E error}) {
    for (final value in values) {
      _invalidValues[value] = error;
    }
    return this;
  }

  /// Clears all configured values.
  void reset() {
    _validValues.clear();
    _invalidValues.clear();
    _defaultError = null;
  }

  @override
  ValidationResult<T, E> validate(T value) {
    if (_validValues.contains(value)) {
      return Valid(value);
    }

    if (_invalidValues.containsKey(value)) {
      return Invalid(_invalidValues[value] as E);
    }

    if (_defaultError != null) {
      return Invalid(_defaultError as E);
    }

    // Default behavior: valid if not explicitly invalid
    return Valid(value);
  }
}

/// A mock validator that records all validation calls.
///
/// Useful for verifying that validators are called with expected values.
///
/// ## Example
///
/// ```dart
/// final spy = SpyValidator<String, String>(actualValidator);
///
/// spy.validate('test');
/// spy.validate('hello');
///
/// expect(spy.calls, ['test', 'hello']);
/// expect(spy.callCount, 2);
/// expect(spy.lastCall, 'hello');
/// ```
class SpyValidator<T, E> extends Formix<T, E> {
  /// The underlying validator to spy on.
  final Formix<T, E> validator;

  /// All values that were validated.
  final List<T> calls = [];

  /// Creates a spy validator wrapping the given validator.
  SpyValidator(this.validator);

  /// Number of times [validate] was called.
  int get callCount => calls.length;

  /// Whether [validate] was called at least once.
  bool get wasCalled => calls.isNotEmpty;

  /// The last value validated, or null if never called.
  T? get lastCall => calls.isNotEmpty ? calls.last : null;

  /// Clears all recorded calls.
  void reset() => calls.clear();

  @override
  ValidationResult<T, E> validate(T value) {
    calls.add(value);
    return validator.validate(value);
  }
}

/// A validator that always returns valid.
///
/// Useful as a placeholder in tests.
class AlwaysValidValidator<T, E> extends Formix<T, E> {
  @override
  ValidationResult<T, E> validate(T value) => Valid(value);
}

/// A validator that always returns invalid with a fixed error.
///
/// Useful for testing error handling.
class AlwaysInvalidValidator<T, E> extends Formix<T, E> {
  /// The error to return.
  final E error;

  /// Creates a validator that always returns the given error.
  AlwaysInvalidValidator(this.error);

  @override
  ValidationResult<T, E> validate(T value) => Invalid(error);
}
