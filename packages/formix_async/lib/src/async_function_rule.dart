import 'package:formix_core/formix_core.dart';
import 'async_rule.dart';
import 'cancellation_token.dart';

/// Async rule defined by a validator function.
class AsyncFunctionRule<T, E> extends AsyncRule<T, E> {
  /// Creates a rule from an async [validator] function.
  const AsyncFunctionRule({required this.validator});

  /// The async validation function.
  ///
  /// Implementations should check [CancellationToken] if provided.
  final Future<ValidationResult<T, E>> Function(
    T value,
    CancellationToken? token,
  ) validator;

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) {
    final future = validator(value, token);
    if (timeout == null) return future;
    return future.timeout(timeout);
  }
}
