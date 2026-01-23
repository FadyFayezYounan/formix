import 'dart:async';
import 'package:formix_core/formix_core.dart';
import 'async_formix.dart';
import 'cancellation_token.dart';

/// An async validator that uses a custom validation function.
///
/// Supports debouncing, throttling, and timeout.
///
/// ## Example
///
/// ```dart
/// final usernameValidator = AsyncFunctionRule<String, String>(
///   validator: (username) async {
///     final available = await apiClient.checkUsername(username);
///     return available
///       ? Valid(username)
///       : Invalid('Username already taken');
///   },
///   debounce: Duration(milliseconds: 500),
///   timeout: Duration(seconds: 5),
/// );
/// ```
class AsyncFunctionRule<T, E> extends AsyncFormix<T, E> {
  /// The async validation function.
  final Future<ValidationResult<T, E>> Function(T value) validator;

  /// Debounce duration. If set, validation will wait for this duration
  /// after the last call before executing.
  final Duration? debounce;

  /// Timeout duration. If validation exceeds this duration,
  /// a [TimeoutException] will be thrown.
  final Duration? timeout;

  /// Error to return when validation times out.
  /// If not provided, a [TimeoutException] will be thrown.
  final E? timeoutError;

  Timer? _debounceTimer;
  Completer<ValidationResult<T, E>>? _pendingResult;

  /// Creates an async function rule.
  ///
  /// - [validator]: The async validation function.
  /// - [debounce]: Optional debounce duration.
  /// - [timeout]: Optional timeout duration.
  /// - [timeoutError]: Error to return on timeout (instead of throwing).
  AsyncFunctionRule({
    required this.validator,
    this.debounce,
    this.timeout,
    this.timeoutError,
  });

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final effectiveTimeout = timeout ?? this.timeout;

    // Handle debouncing
    if (debounce != null) {
      _debounceTimer?.cancel();
      _pendingResult?.complete(Valid(value)); // Complete previous with valid

      final completer = Completer<ValidationResult<T, E>>();
      _pendingResult = completer;

      _debounceTimer = Timer(debounce!, () async {
        if (token?.isCancelled ?? false) {
          completer.completeError(CancelledException());
          return;
        }

        try {
          final result = await _executeWithTimeout(value, effectiveTimeout);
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

    // No debouncing - execute directly
    token?.throwIfCancelled();
    return _executeWithTimeout(value, effectiveTimeout);
  }

  Future<ValidationResult<T, E>> _executeWithTimeout(
    T value,
    Duration? timeout,
  ) async {
    if (timeout == null) {
      return validator(value);
    }

    try {
      return await validator(value).timeout(timeout);
    } on TimeoutException {
      if (timeoutError != null) {
        return Invalid(timeoutError as E);
      }
      rethrow;
    }
  }

  /// Cancels any pending debounced validation.
  void cancel() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _pendingResult = null;
  }
}
