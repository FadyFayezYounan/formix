import '../validation_result.dart';
import 'async_formix.dart';

/// Chains async validators sequentially.
///
/// Unlike [AsyncAllOf] which runs validators in parallel, [AsyncChain]
/// runs validators one at a time in sequence, stopping at the first error.
///
/// ## Example
///
/// ```dart
/// final validator = AsyncChain<String, String>([
///   parseEmailRule,
///   checkDomainRule,
///   checkBlacklistRule,
/// ]);
///
/// final result = await validator.validate('test@example.com');
/// ```
///
/// ## When to Use
///
/// Use [AsyncChain] when:
/// - Validation order matters
/// - Later validators depend on earlier ones succeeding
/// - You want to avoid unnecessary async operations
/// - Rate limiting requires sequential execution
///
/// For independent validators that can run in parallel, use [AsyncAllOf].
///
/// ## Performance
///
/// Validators run sequentially, so total time is the sum of all
/// validator times (worst case). Use [AsyncAllOf] if validators
/// are independent and can run in parallel.
class AsyncChain<T, E> extends AsyncFormix<T, E> {
  /// Creates an [AsyncChain] validator.
  const AsyncChain(this.validators);

  /// The list of async validators to run sequentially.
  final List<AsyncFormix<T, E>> validators;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    if (validators.isEmpty) {
      return Valid(value);
    }

    // Run validators sequentially
    for (final validator in validators) {
      final result = await validator.validate(value);
      if (result.isInvalid) {
        return result;
      }
    }

    return Valid(value);
  }
}
