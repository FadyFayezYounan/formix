import 'package:formix_core/formix_core.dart';
import 'cancellation_token.dart';

/// The root abstraction for async validators in Formix.
///
/// [T] is the type of value being validated.
/// [E] is the error type (user-defined: String, enum, sealed class, etc.).
abstract class AsyncFormix<T, E> {
  /// Creates an [AsyncFormix] instance.
  const AsyncFormix();

  /// Validates [value] asynchronously and returns a [ValidationResult].
  ///
  /// Implementations should check [token] and honor cancellation.
  /// Optional [timeout] applies to the async operation.
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  });
}
