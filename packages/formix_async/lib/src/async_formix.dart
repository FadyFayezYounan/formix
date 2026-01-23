import 'package:formix_core/formix_core.dart';
import 'cancellation_token.dart';

/// Abstract class for async validators.
///
/// Extends the synchronous [Formix] interface with async capabilities.
///
/// ## Example
///
/// ```dart
/// class UsernameAvailabilityValidator extends AsyncFormix<String, String> {
///   final ApiClient apiClient;
///
///   UsernameAvailabilityValidator(this.apiClient);
///
///   @override
///   Future<ValidationResult<String, String>> validateAsync(
///     String value, {
///     CancellationToken? token,
///     Duration? timeout,
///   }) async {
///     final available = await apiClient.checkUsername(value);
///     return available
///       ? Valid(value)
///       : Invalid('Username already taken');
///   }
/// }
/// ```
abstract class AsyncFormix<T, E> {
  /// Validates the value asynchronously.
  ///
  /// - [value]: The value to validate.
  /// - [token]: Optional cancellation token to cancel the validation.
  /// - [timeout]: Optional timeout duration. If exceeded, throws [TimeoutException].
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  });
}

/// Extension to convert sync validators to async validators.
extension FormixToAsyncExtension<T, E> on Formix<T, E> {
  /// Converts this synchronous validator to an async validator.
  ///
  /// ```dart
  /// final syncValidator = StringRules.email(error: 'Invalid');
  /// final asyncValidator = syncValidator.toAsync();
  /// final result = await asyncValidator.validateAsync('test@example.com');
  /// ```
  AsyncFormix<T, E> toAsync() => _SyncToAsyncAdapter(this);
}

class _SyncToAsyncAdapter<T, E> extends AsyncFormix<T, E> {
  final Formix<T, E> _sync;

  _SyncToAsyncAdapter(this._sync);

  @override
  Future<ValidationResult<T, E>> validateAsync(
    T value, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    token?.throwIfCancelled();
    return _sync.validate(value);
  }
}
