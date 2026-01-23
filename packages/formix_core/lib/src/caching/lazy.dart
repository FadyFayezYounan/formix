import '../formix.dart';
import '../validation_result.dart';

/// A validator that defers instantiation until first use.
///
/// The validator is only created when [validate] is called for the first time.
/// Subsequent calls reuse the same instance.
///
/// ```dart
/// final validator = Validate.lazy(() => Validate.all([
///   StringRules.required(error: 'Required'),
///   _buildExpensiveValidator(), // Only created on first validate()
/// ]));
///
/// // Validator not yet created
/// validator.validate('test'); // Now created and cached
/// validator.validate('test2'); // Reuses same instance
/// ```
///
/// This is useful for:
/// - Validators with expensive setup/initialization
/// - Conditional validators that may never be used
/// - Breaking circular dependencies between validators
/// - Reducing startup time by deferring validator construction
class LazyFormix<T, E> extends Formix<T, E> {
  /// Creates a lazy validator from a [factory] function.
  ///
  /// The factory is called at most once, on first [validate] call.
  LazyFormix(this._factory);

  final Formix<T, E> Function() _factory;
  Formix<T, E>? _instance;

  /// Returns the underlying validator, creating it if necessary.
  Formix<T, E> get validator => _instance ??= _factory();

  /// Returns `true` if the validator has been instantiated.
  bool get isInstantiated => _instance != null;

  @override
  ValidationResult<T, E> validate(T value) => validator.validate(value);

  /// Forces instantiation of the underlying validator.
  ///
  /// Normally the validator is created lazily on first [validate] call.
  /// Call this method to eagerly create it.
  ///
  /// ```dart
  /// final lazy = Validate.lazy(() => expensiveValidator());
  /// lazy.materialize(); // Create now instead of on first validate
  /// ```
  void materialize() {
    _instance ??= _factory();
  }

  /// Resets the lazy validator, allowing the factory to be called again.
  ///
  /// The next [validate] call will create a new instance.
  ///
  /// ```dart
  /// final lazy = Validate.lazy(() => createValidator());
  /// lazy.validate('test'); // Creates instance
  /// lazy.reset(); // Discards instance
  /// lazy.validate('test'); // Creates new instance
  /// ```
  void reset() {
    _instance = null;
  }
}

/// A validator that conditionally creates itself based on a condition.
///
/// The validator is only created and used when the condition is met.
/// If the condition is not met, validation passes automatically.
///
/// ```dart
/// final premiumValidator = ConditionalLazyFormix(
///   condition: (value) => isPremiumUser,
///   factory: () => _buildPremiumValidationRules(),
/// );
///
/// // If not premium user, skips validation entirely
/// // If premium user, creates and runs the validator
/// ```
class ConditionalLazyFormix<T, E> extends Formix<T, E> {
  /// Creates a conditional lazy validator.
  ///
  /// [condition] determines whether to run validation.
  /// [factory] creates the validator when needed.
  ConditionalLazyFormix({
    required this.condition,
    required Formix<T, E> Function() factory,
  }) : _factory = factory;

  /// The condition that determines whether to validate.
  final bool Function(T value) condition;
  final Formix<T, E> Function() _factory;
  Formix<T, E>? _instance;

  /// Returns the underlying validator, creating it if necessary.
  Formix<T, E> get validator => _instance ??= _factory();

  /// Returns `true` if the validator has been instantiated.
  bool get isInstantiated => _instance != null;

  @override
  ValidationResult<T, E> validate(T value) {
    if (!condition(value)) {
      return Valid(value);
    }
    return validator.validate(value);
  }

  /// Resets the lazy validator.
  void reset() {
    _instance = null;
  }
}
