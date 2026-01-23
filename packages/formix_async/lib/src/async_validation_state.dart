import 'package:formix_core/formix_core.dart';

/// Represents the state of an async validation operation.
///
/// Used for tracking validation progress in UI.
///
/// ## Example
///
/// ```dart
/// AsyncValidationState<String, String> state = AsyncValidationState.idle();
///
/// // When validation starts
/// state = AsyncValidationState.validating();
///
/// // When validation completes
/// state = AsyncValidationState.completed(result);
///
/// // In UI
/// switch (state) {
///   case IdleState():
///     return SizedBox.shrink();
///   case ValidatingState():
///     return CircularProgressIndicator();
///   case CompletedState(:final result):
///     return result.isValid
///       ? Icon(Icons.check)
///       : Text(result.errorOrNull!);
/// }
/// ```
sealed class AsyncValidationState<T, E> {
  const AsyncValidationState._();

  /// Creates an idle state (no validation in progress or completed).
  factory AsyncValidationState.idle() = IdleState<T, E>;

  /// Creates a validating state (validation in progress).
  factory AsyncValidationState.validating() = ValidatingState<T, E>;

  /// Creates a completed state with the validation result.
  factory AsyncValidationState.completed(ValidationResult<T, E> result) =
      CompletedState<T, E>;

  /// Creates an error state (validation failed due to an error).
  factory AsyncValidationState.error(Object error, [StackTrace? stackTrace]) =
      ErrorState<T, E>;

  /// Whether validation is currently in progress.
  bool get isValidating => this is ValidatingState<T, E>;

  /// Whether validation has completed.
  bool get isCompleted => this is CompletedState<T, E>;

  /// Whether validation resulted in an error.
  bool get isError => this is ErrorState<T, E>;

  /// Whether the state is idle.
  bool get isIdle => this is IdleState<T, E>;

  /// The validation result, if completed.
  ValidationResult<T, E>? get resultOrNull =>
      this is CompletedState<T, E>
          ? (this as CompletedState<T, E>).result
          : null;
}

/// Idle state - no validation in progress or completed.
final class IdleState<T, E> extends AsyncValidationState<T, E> {
  /// Creates an idle state.
  const IdleState() : super._();
}

/// Validating state - validation in progress.
final class ValidatingState<T, E> extends AsyncValidationState<T, E> {
  /// Creates a validating state.
  const ValidatingState() : super._();
}

/// Completed state - validation finished with a result.
final class CompletedState<T, E> extends AsyncValidationState<T, E> {
  /// The validation result.
  final ValidationResult<T, E> result;

  /// Creates a completed state with the given result.
  const CompletedState(this.result) : super._();
}

/// Error state - validation failed due to an error.
final class ErrorState<T, E> extends AsyncValidationState<T, E> {
  /// The error that occurred.
  final Object error;

  /// The stack trace of the error.
  final StackTrace? stackTrace;

  /// Creates an error state with the given error.
  const ErrorState(this.error, [this.stackTrace]) : super._();
}
