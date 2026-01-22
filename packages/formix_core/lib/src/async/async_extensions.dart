import 'dart:async';

import '../formix.dart';
import '../validation_result.dart';
import 'async_formix.dart';
import 'async_rule.dart';

/// Extensions for composing and enhancing async validators.
extension AsyncFormixExtensions<T, E> on AsyncFormix<T, E> {
  /// Chains this validator with another async validator.
  ///
  /// Validates with this validator first, then with [other] if this succeeds.
  /// Equivalent to [AsyncChain] but more fluent.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final validator = emailFormatRule
  ///   .andThen(emailUniqueRule)
  ///   .andThen(emailDomainRule);
  ///
  /// final result = await validator.validate('test@example.com');
  /// ```
  AsyncFormix<T, E> andThen(AsyncFormix<T, E> other) {
    return _AsyncAndThen(this, other);
  }

  /// Adds a timeout to this async validator.
  ///
  /// If validation doesn't complete within [timeout], returns an error.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final validator = slowApiValidator.withTimeout(
  ///   Duration(seconds: 5),
  ///   timeoutError: 'Validation timed out',
  /// );
  ///
  /// final result = await validator.validate('test@example.com');
  /// ```
  ///
  /// ## Use Cases
  ///
  /// - Preventing slow validators from blocking UI
  /// - Enforcing SLA requirements
  /// - Failing fast on network issues
  AsyncFormix<T, E> withTimeout(
    Duration timeout, {
    required E timeoutError,
  }) {
    return _AsyncWithTimeout(this, timeout, timeoutError);
  }

  /// Debounces this async validator.
  ///
  /// Delays validation until [duration] has passed without new input.
  /// Useful for real-time validation to avoid excessive API calls.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final validator = emailUniqueRule.debounce(
  ///   Duration(milliseconds: 500),
  /// );
  ///
  /// // Only validates after 500ms of no input changes
  /// final result = await validator.validate('test@example.com');
  /// ```
  ///
  /// ## Use Cases
  ///
  /// - Real-time form validation
  /// - Search-as-you-type validation
  /// - Rate-limited APIs
  /// - Reducing server load
  ///
  /// **Note**: Each call to validate() resets the debounce timer.
  AsyncFormix<T, E> debounce(Duration duration) {
    return _AsyncDebounce(this, duration);
  }

  /// Maps the error type of this async validator.
  ///
  /// Useful for converting between error representations.
  ///
  /// ## Example
  ///
  /// ```dart
  /// enum ApiError { timeout, serverError, notFound }
  ///
  /// final stringValidator = apiValidator.mapError((e) => e.toString());
  /// ```
  AsyncFormix<T, EOut> mapError<EOut>(EOut Function(E error) mapper) {
    return _AsyncMapError(this, mapper);
  }
}

/// Extension to convert sync validators to async validators.
extension SyncToAsyncExtension<T, E> on Formix<T, E> {
  /// Converts this synchronous validator to an async validator.
  ///
  /// The sync validation runs immediately but returns a [Future]
  /// for compatibility with async validators.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final syncValidator = StringRules.email(error: 'Invalid');
  /// final asyncValidator = syncValidator.toAsync();
  ///
  /// // Can now be composed with async validators
  /// final combined = asyncValidator.andThen(emailUniqueRule);
  /// ```
  ///
  /// ## Use Cases
  ///
  /// - Mixing sync and async validators in chains
  /// - Reusing existing sync validators in async contexts
  /// - Gradual migration from sync to async validation
  AsyncFormix<T, E> toAsync() {
    return _SyncToAsync(this);
  }
}

// Implementation classes

class _AsyncAndThen<T, E> extends AsyncFormix<T, E> {
  const _AsyncAndThen(this.first, this.second);

  final AsyncFormix<T, E> first;
  final AsyncFormix<T, E> second;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    final firstResult = await first.validate(value);
    if (firstResult.isInvalid) {
      return firstResult;
    }
    return second.validate(value);
  }
}

class _AsyncWithTimeout<T, E> extends AsyncFormix<T, E> {
  const _AsyncWithTimeout(this.validator, this.timeout, this.timeoutError);

  final AsyncFormix<T, E> validator;
  final Duration timeout;
  final E timeoutError;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    try {
      return await validator.validate(value).timeout(timeout);
    } on TimeoutException {
      return Invalid(timeoutError);
    }
  }
}

class _AsyncDebounce<T, E> extends AsyncFormix<T, E> {
  _AsyncDebounce(this.validator, this.duration);

  final AsyncFormix<T, E> validator;
  final Duration duration;
  Timer? _timer;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    final completer = Completer<ValidationResult<T, E>>();

    _timer?.cancel();
    _timer = Timer(duration, () async {
      try {
        final result = await validator.validate(value);
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });

    return completer.future;
  }
}

class _AsyncMapError<T, EIn, EOut> extends AsyncFormix<T, EOut> {
  const _AsyncMapError(this.validator, this.mapper);

  final AsyncFormix<T, EIn> validator;
  final EOut Function(EIn error) mapper;

  @override
  AsyncValidationResult<T, EOut> validate(T value) async {
    final result = await validator.validate(value);
    return result.mapError(mapper);
  }
}

class _SyncToAsync<T, E> extends AsyncFormix<T, E> {
  const _SyncToAsync(this.validator);

  final Formix<T, E> validator;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    return validator.validate(value);
  }
}
