/// Cancellation token for async validation.
class CancellationToken {
  CancellationToken._();

  bool _isCancelled = false;
  final List<void Function()> _callbacks = [];

  /// Returns `true` if cancellation was requested.
  bool get isCancelled => _isCancelled;

  /// Throws a [ValidationCancelledException] if cancelled.
  void throwIfCancelled([String? reason]) {
    if (_isCancelled) {
      throw ValidationCancelledException(reason);
    }
  }

  void _cancel([String? reason]) {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final callback in List<void Function()>.from(_callbacks)) {
      callback();
    }
    _callbacks.clear();
  }

  /// Registers [callback] to run when cancellation is requested.
  void onCancel(void Function() callback) {
    if (_isCancelled) {
      callback();
      return;
    }
    _callbacks.add(callback);
  }
}

/// Controls a [CancellationToken].
class CancellationTokenSource {
  /// Creates a new token source, optionally linked to a [parent].
  CancellationTokenSource({CancellationToken? parent}) {
    if (parent != null) {
      if (parent.isCancelled) {
        _token._cancel();
      } else {
        parent.onCancel(() => _token._cancel());
      }
    }
  }

  final CancellationToken _token = CancellationToken._();

  /// The token to pass to async validators.
  CancellationToken get token => _token;

  /// Requests cancellation.
  void cancel([String? reason]) => _token._cancel(reason);
}

/// Thrown when an async validation is cancelled.
class ValidationCancelledException implements Exception {
  ValidationCancelledException([this.reason]);

  final String? reason;

  @override
  String toString() =>
      reason == null ? 'ValidationCancelledException' : reason!;
}
