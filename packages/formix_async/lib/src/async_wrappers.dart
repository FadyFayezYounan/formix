import 'dart:async';

import 'package:formix_core/formix_core.dart';

import 'async_formix.dart';
import 'cancellation_token.dart';

/// Extension helpers for async validators.
extension AsyncFormixExtensions<T, E> on AsyncFormix<T, E> {
  /// Debounces validation by [duration].
  AsyncFormix<T, E> debounce(Duration duration) =>
      DebouncedAsyncFormix<T, E>(this, duration);

  /// Throttles validation to at most once per [duration].
  AsyncFormix<T, E> throttle(Duration duration) =>
      ThrottledAsyncFormix<T, E>(this, duration);

  /// Deduplicates concurrent requests for the same input value.
  AsyncFormix<T, E> dedupe() => DedupedAsyncFormix<T, E>(this);

  /// Applies a default [duration] timeout to async validation.
  AsyncFormix<T, E> withTimeout(Duration duration) =>
      TimeoutAsyncFormix<T, E>(this, duration);
}

/// Debounce wrapper for async validators.
class DebouncedAsyncFormix<T, E> extends AsyncFormix<T, E> {
  DebouncedAsyncFormix(this._validator, this._debounce);

  final AsyncFormix<T, E> _validator;
  final Duration _debounce;

  Timer? _timer;
  Completer<ValidationResult<T, E>>? _completer;
  CancellationTokenSource? _tokenSource;

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) {
    _timer?.cancel();
    _tokenSource?.cancel('Superseded by debounce');

    final previousCompleter = _completer;
    if (previousCompleter != null && !previousCompleter.isCompleted) {
      previousCompleter.completeError(
        ValidationCancelledException('Superseded by debounce'),
      );
    }

    final completer = Completer<ValidationResult<T, E>>();
    _completer = completer;

    final tokenSource = CancellationTokenSource(parent: token);
    _tokenSource = tokenSource;

    tokenSource.token.onCancel(() {
      if (identical(_completer, completer) && !completer.isCompleted) {
        completer.completeError(ValidationCancelledException());
      }
    });

    _timer = Timer(_debounce, () async {
      try {
        final result = await _validator.validateAsync(
          value,
          token: tokenSource.token,
          timeout: timeout,
        );
        if (identical(_completer, completer) && !completer.isCompleted) {
          completer.complete(result);
        }
      } catch (error, stackTrace) {
        if (identical(_completer, completer) && !completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      }
    });

    return completer.future;
  }
}

/// Throttle wrapper for async validators.
class ThrottledAsyncFormix<T, E> extends AsyncFormix<T, E> {
  ThrottledAsyncFormix(this._validator, this._window);

  final AsyncFormix<T, E> _validator;
  final Duration _window;

  DateTime? _lastStart;
  Future<ValidationResult<T, E>>? _lastFuture;
  ValidationResult<T, E>? _lastResult;
  Object? _lastError;
  StackTrace? _lastStackTrace;

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) {
    final now = DateTime.now();
    if (_lastStart != null && now.difference(_lastStart!) < _window) {
      if (_lastError != null) {
        return Future<ValidationResult<T, E>>.error(
          _lastError!,
          _lastStackTrace,
        );
      }
      if (_lastResult != null) {
        return Future<ValidationResult<T, E>>.value(_lastResult);
      }
      if (_lastFuture != null) return _lastFuture!;
    }

    _lastStart = now;
    final future = _validator.validateAsync(
      value,
      token: token,
      timeout: timeout,
    );
    _lastFuture = future;

    future.then(
      (result) {
        _lastResult = result;
        _lastError = null;
        _lastStackTrace = null;
      },
      onError: (Object error, StackTrace stackTrace) {
        _lastError = error;
        _lastStackTrace = stackTrace;
        _lastResult = null;
      },
    );

    return future;
  }
}

/// Deduplication wrapper for async validators.
class DedupedAsyncFormix<T, E> extends AsyncFormix<T, E> {
  DedupedAsyncFormix(this._validator);

  final AsyncFormix<T, E> _validator;
  final Map<T, Future<ValidationResult<T, E>>> _inFlight = {};

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) {
    final existing = _inFlight[value];
    if (existing != null) return existing;

    final future = _validator.validateAsync(
      value,
      token: token,
      timeout: timeout,
    );
    _inFlight[value] = future;

    future.whenComplete(() => _inFlight.remove(value));
    return future;
  }
}

/// Timeout wrapper for async validators.
class TimeoutAsyncFormix<T, E> extends AsyncFormix<T, E> {
  TimeoutAsyncFormix(this._validator, this._timeout);

  final AsyncFormix<T, E> _validator;
  final Duration _timeout;

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) {
    final effectiveTimeout = timeout ?? _timeout;
    return _validator.validateAsync(
      value,
      token: token,
      timeout: effectiveTimeout,
    );
  }
}
