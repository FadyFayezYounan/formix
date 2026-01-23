/// Exception thrown when an operation is cancelled.
class CancelledException implements Exception {
  /// The message describing the cancellation.
  final String message;

  /// Creates a [CancelledException] with an optional message.
  CancelledException([this.message = 'Operation was cancelled']);

  @override
  String toString() => 'CancelledException: $message';
}

/// A token that can be used to cancel async operations.
///
/// ## Example
///
/// ```dart
/// final token = CancellationToken();
///
/// // Start async validation
/// final future = validator.validateAsync(value, token: token);
///
/// // Cancel if needed
/// token.cancel();
///
/// try {
///   await future;
/// } on CancelledException {
///   print('Validation was cancelled');
/// }
/// ```
class CancellationToken {
  bool _isCancelled = false;

  /// Whether this token has been cancelled.
  bool get isCancelled => _isCancelled;

  /// Cancels any operations using this token.
  void cancel() {
    _isCancelled = true;
  }

  /// Throws [CancelledException] if this token has been cancelled.
  void throwIfCancelled() {
    if (_isCancelled) {
      throw CancelledException();
    }
  }

  /// Resets the cancellation state.
  void reset() {
    _isCancelled = false;
  }
}

/// A cancellation token source that can create linked tokens.
///
/// ## Example
///
/// ```dart
/// final source = CancellationTokenSource();
///
/// // Create multiple linked tokens
/// final token1 = source.token;
/// final token2 = source.token;
///
/// // Cancelling the source cancels all linked tokens
/// source.cancel();
/// ```
class CancellationTokenSource {
  final CancellationToken _token = CancellationToken();

  /// Gets the cancellation token for this source.
  CancellationToken get token => _token;

  /// Whether this source has been cancelled.
  bool get isCancelled => _token.isCancelled;

  /// Cancels all operations using tokens from this source.
  void cancel() => _token.cancel();

  /// Resets the cancellation state.
  void reset() => _token.reset();
}
