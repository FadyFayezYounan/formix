import '../validation_result.dart';
import 'async_formix.dart';

/// Base class for async validation rules.
///
/// A rule is a specialized [AsyncFormix] that represents a single
/// validation constraint. Rules can be composed together to form
/// complex validation logic.
///
/// See also:
/// - [AsyncPredicateRule] for simple boolean async checks
/// - [AsyncFunctionRule] for custom async validation logic
abstract class AsyncRule<T, E> extends AsyncFormix<T, E> {
  /// Creates an async rule.
  const AsyncRule();
}

/// An async rule based on a predicate function.
///
/// The simplest form of async validation - checks if an asynchronous
/// predicate returns true.
///
/// ## Example
///
/// ```dart
/// final emailUniqueRule = AsyncPredicateRule<String, String>(
///   predicate: (email) async {
///     final response = await http.get('/check-email?email=$email');
///     return response.statusCode == 404; // 404 means available
///   },
///   error: 'Email already taken',
/// );
/// ```
///
/// ## Common Use Cases
///
/// - Checking uniqueness against a database or API
/// - Validating against external services
/// - File existence checks
/// - Remote configuration validation
class AsyncPredicateRule<T, E> extends AsyncRule<T, E> {
  /// Creates an async predicate rule.
  const AsyncPredicateRule({
    required this.predicate,
    required this.error,
  });

  /// The async predicate function that determines validity.
  ///
  /// Should return [true] if the value is valid, [false] otherwise.
  /// Can perform async operations like API calls, database queries, etc.
  final Future<bool> Function(T value) predicate;

  /// The error to return if the predicate returns false.
  final E error;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    try {
      final isValid = await predicate(value);
      return isValid ? Valid(value) : Invalid(error);
    } catch (e) {
      // If predicate throws, treat as validation failure
      return Invalid(error);
    }
  }
}

/// An async rule based on a custom validation function.
///
/// Provides full control over the validation logic and result,
/// including the ability to return different errors based on conditions.
///
/// ## Example
///
/// ```dart
/// final passwordStrengthRule = AsyncFunctionRule<String, String>(
///   validator: (password) async {
///     final response = await http.post('/check-password-strength',
///       body: {'password': password},
///     );
///
///     final data = jsonDecode(response.body);
///     if (data['score'] < 3) {
///       return Invalid('Password too weak: ${data['message']}');
///     }
///     return Valid(password);
///   },
/// );
/// ```
///
/// ## When to Use
///
/// Use [AsyncFunctionRule] when you need:
/// - Multiple different error messages based on conditions
/// - Access to the full [ValidationResult] API
/// - Complex async validation logic
/// - Server-side validation with detailed responses
///
/// For simple pass/fail checks, prefer [AsyncPredicateRule].
class AsyncFunctionRule<T, E> extends AsyncRule<T, E> {
  /// Creates an async function rule.
  const AsyncFunctionRule({required this.validator});

  /// The async validation function.
  ///
  /// Should return a [Future] that resolves to a [ValidationResult].
  /// Can return [Valid], [Invalid], or [InvalidAll] based on the validation logic.
  final Future<ValidationResult<T, E>> Function(T value) validator;

  @override
  AsyncValidationResult<T, E> validate(T value) async {
    try {
      return await validator(value);
    } catch (e) {
      // If validator throws, propagate the exception
      // (unlike AsyncPredicateRule which returns Invalid)
      rethrow;
    }
  }
}
