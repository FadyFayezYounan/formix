import 'package:formix_core/formix_core.dart';

import 'async_formix.dart';
import 'cancellation_token.dart';

/// Wraps a sync [Formix] validator to be used as [AsyncFormix].
class SyncToAsyncFormix<T, E> extends AsyncFormix<T, E> {
  const SyncToAsyncFormix(this._validator);

  final Formix<T, E> _validator;

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    token?.throwIfCancelled();
    final result = _validator.validate(value);
    token?.throwIfCancelled();
    return result;
  }
}

/// Extension to lift sync validators into async form.
extension FormixAsyncExtension<T, E> on Formix<T, E> {
  /// Wraps this validator as [AsyncFormix].
  AsyncFormix<T, E> asAsync() => SyncToAsyncFormix<T, E>(this);
}
