/// Async validation support for the Formix ecosystem.
///
/// This package provides async validation capabilities including:
/// - `AsyncFormix` abstract class for async validators
/// - `AsyncFunctionRule` for custom async validation logic
/// - Debouncing and throttling support
/// - Cancellation token support
/// - Timeout handling
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_async/formix_async.dart';
///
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
///
/// // Usage
/// final result = await usernameValidator.validateAsync('john_doe');
/// ```
library formix_async;

export 'package:formix_core/formix_core.dart';
export 'src/async_formix.dart';
export 'src/async_function_rule.dart';
export 'src/cancellation_token.dart';
export 'src/async_validation_state.dart';
