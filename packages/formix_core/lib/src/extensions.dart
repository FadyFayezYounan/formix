import 'formix.dart';
import 'composite/all_of.dart';
import 'composite/any_of.dart';
import 'composite/chain.dart';
import 'composite/conditional.dart';
import 'composite/optional.dart';
import 'composite/transform.dart';
import 'caching/cached.dart';
import 'caching/lru_cached.dart';
import 'caching/lazy.dart';

/// Extension methods for [Formix] that provide ergonomic composition.
extension FormixExtensions<T, E> on Formix<T, E> {
  /// Chains this validator with [next], running [next] only if this passes.
  ///
  /// ```dart
  /// final validator = requiredRule
  ///   .andThen(emailFormatRule)
  ///   .andThen(uniqueEmailRule);
  /// ```
  Formix<T, E> andThen(Formix<T, E> next) => AndThen(this, next);

  /// Conditionally applies this validator based on [condition].
  ///
  /// If [condition] returns `true`, runs this validator.
  /// Otherwise, returns valid without running validation.
  ///
  /// ```dart
  /// final validator = emailRule.when((value) => value.isNotEmpty);
  /// ```
  Formix<T, E> when(bool Function(T value) condition) =>
      When(condition: condition, validator: this);

  /// Conditionally skips this validator based on [condition].
  ///
  /// If [condition] returns `true`, skips validation and returns valid.
  /// Otherwise, runs this validator.
  ///
  /// ```dart
  /// final validator = emailRule.whenNot((value) => value.isEmpty);
  /// ```
  Formix<T, E> whenNot(bool Function(T value) condition) =>
      WhenNot(condition: condition, validator: this);

  /// Makes this validator optional - skips validation when empty.
  ///
  /// By default, uses [_defaultIsEmpty] which checks for empty strings.
  /// Provide custom [isEmpty] predicate for other types.
  ///
  /// ```dart
  /// final optionalEmail = emailRule.optional();
  /// optionalEmail.validate(''); // Valid
  /// optionalEmail.validate('test@example.com'); // Runs validation
  /// ```
  Formix<T, E> optional({bool Function(T value)? isEmpty}) =>
      Optional(validator: this, isEmpty: isEmpty ?? _defaultIsEmpty);

  /// Maps errors from type [E] to type [E2].
  ///
  /// ```dart
  /// final stringErrorValidator = enumValidator.mapError(
  ///   (error) => error.toString(),
  /// );
  /// ```
  Formix<T, E2> mapError<E2>(E2 Function(E error) mapper) =>
      MapError(validator: this, mapper: mapper);

  /// Recovers from validation errors with a default value.
  ///
  /// ```dart
  /// final safeValidator = ageRule.recover(
  ///   onError: (errors) => 0,
  /// );
  /// ```
  Formix<T, E> recover(T Function(List<E> errors) onError) =>
      Recover(validator: this, onError: onError);

  /// Applies side effects without affecting validation.
  ///
  /// ```dart
  /// final debugValidator = emailRule.tap(
  ///   onValid: (value) => print('Valid: $value'),
  ///   onInvalid: (errors) => print('Errors: $errors'),
  /// );
  /// ```
  Formix<T, E> tap({
    void Function(T value)? onValid,
    void Function(List<E> errors)? onInvalid,
  }) =>
      Tap(validator: this, onValid: onValid, onInvalid: onInvalid);

  /// Wraps this validator with single-value caching.
  ///
  /// Returns the cached result if the input value hasn't changed,
  /// avoiding redundant validation computations.
  ///
  /// ```dart
  /// final validator = emailRule.cached();
  ///
  /// validator.validate('test@example.com'); // Computed
  /// validator.validate('test@example.com'); // Cached!
  /// validator.validate('other@example.com'); // Computed
  /// ```
  ///
  /// The returned [CachedFormix] provides additional methods:
  /// - [CachedFormix.invalidate] - Clear the cache
  /// - [CachedFormix.hasCachedResult] - Check if cached
  /// - [CachedFormix.cachedResult] - Access cached result
  CachedFormix<T, E> cached() => CachedFormix(this);

  /// Wraps this validator with LRU (Least Recently Used) caching.
  ///
  /// Caches results for multiple different values. When the cache
  /// reaches capacity, the least recently used entry is evicted.
  ///
  /// ```dart
  /// final validator = searchRule.lruCached(maxSize: 20);
  ///
  /// validator.validate('query1'); // Computed, cached
  /// validator.validate('query2'); // Computed, cached
  /// validator.validate('query1'); // Cache hit!
  /// ```
  ///
  /// [maxSize] determines the maximum number of cached results.
  /// Defaults to 10.
  LruCachedFormix<T, E> lruCached({int maxSize = 10}) =>
      LruCachedFormix(this, maxSize: maxSize);
}

/// Static factory class for creating validators.
///
/// Provides a clean, readable API for common patterns:
///
/// ```dart
/// final validator = Validate.all<String, String>([
///   rule1,
///   rule2,
/// ]);
/// ```
abstract final class Validate {
  /// Creates a validator that requires ALL rules to pass (AND logic).
  ///
  /// Fails fast on the first error.
  ///
  /// ```dart
  /// final validator = Validate.all<String, String>([
  ///   requiredRule,
  ///   emailRule,
  /// ]);
  /// ```
  static Formix<T, E> all<T, E>(List<Formix<T, E>> validators) =>
      AllOf(validators);

  /// Creates a validator that requires ALL rules to pass, collecting all errors.
  ///
  /// Continues validation after errors to collect all failures.
  ///
  /// ```dart
  /// final validator = Validate.allCollect<String, String>([
  ///   requiredRule,
  ///   emailRule,
  /// ]);
  /// ```
  static Formix<T, E> allCollect<T, E>(List<Formix<T, E>> validators) =>
      AllOfCollect(validators);

  /// Creates a validator that requires AT LEAST ONE rule to pass (OR logic).
  ///
  /// ```dart
  /// final validator = Validate.any<String, String>([
  ///   emailRule,
  ///   phoneRule,
  /// ]);
  /// ```
  static Formix<T, E> any<T, E>(
    List<Formix<T, E>> validators, {
    E? fallbackError,
  }) =>
      AnyOf(validators, fallbackError: fallbackError);

  /// Creates a validator that chains validators sequentially.
  ///
  /// Only proceeds to the next validator if the previous passes.
  ///
  /// ```dart
  /// final validator = Validate.chain<String, String>([
  ///   requiredRule,
  ///   emailRule,
  ///   uniqueEmailRule,
  /// ]);
  /// ```
  static Formix<T, E> chain<T, E>(List<Formix<T, E>> validators) =>
      Chain(validators);

  /// Creates a conditional validator.
  ///
  /// If [condition] returns `true`, runs [then].
  /// Otherwise, runs [orElse] if provided, or returns valid.
  ///
  /// ```dart
  /// final validator = Validate.when<String, String>(
  ///   condition: (value) => value.startsWith('+'),
  ///   then: phoneRule,
  ///   orElse: emailRule,
  /// );
  /// ```
  static Formix<T, E> when<T, E>({
    required bool Function(T value) condition,
    required Formix<T, E> then,
    Formix<T, E>? orElse,
  }) =>
      WhenElse(
        condition: condition,
        thenValidator: then,
        elseValidator: orElse,
      );

  /// Creates a transform validator that parses input before validation.
  ///
  /// ```dart
  /// final validator = Validate.transform<String, int, String>(
  ///   transform: int.tryParse,
  ///   onNull: 'Please enter a valid number',
  ///   then: positiveRule,
  /// );
  /// ```
  static Formix<TIn, E> transform<TIn, TOut, E>({
    required TOut? Function(TIn value) transform,
    required E onNull,
    required Formix<TOut, E> then,
  }) =>
      Transform(transform: transform, onNull: onNull, then: then);

  /// Creates a lazily-instantiated validator.
  ///
  /// The validator is only created when [validate] is called for the first time.
  /// Subsequent calls reuse the same instance.
  ///
  /// ```dart
  /// final validator = Validate.lazy(() => Validate.all([
  ///   StringRules.required(error: 'Required'),
  ///   _buildExpensiveValidator(), // Only created on first validate()
  /// ]));
  /// ```
  ///
  /// This is useful for:
  /// - Validators with expensive setup/initialization
  /// - Conditional validators that may never be used
  /// - Breaking circular dependencies between validators
  static Formix<T, E> lazy<T, E>(Formix<T, E> Function() factory) =>
      LazyFormix(factory);

  /// Creates a validator that requires ALL rules to pass, collecting up to
  /// [maxErrors] errors.
  ///
  /// Similar to [allCollect], but stops collecting errors once the limit
  /// is reached. This improves performance when you only need to show a
  /// limited number of errors.
  ///
  /// ```dart
  /// final validator = Validate.allCollectLimited<String, String>(
  ///   [rule1, rule2, rule3, rule4, rule5],
  ///   maxErrors: 3, // Stop after 3 errors
  /// );
  /// ```
  static Formix<T, E> allCollectLimited<T, E>(
    List<Formix<T, E>> validators, {
    int maxErrors = 5,
  }) =>
      AllOfCollectLimited(validators, maxErrors: maxErrors);

  /// Creates a conditional lazy validator.
  ///
  /// The validator is only created and used when [condition] returns `true`.
  /// If the condition is not met, validation passes automatically.
  ///
  /// ```dart
  /// final validator = Validate.lazyWhen<String, String>(
  ///   condition: (value) => value.isNotEmpty,
  ///   factory: () => emailValidator,
  /// );
  /// ```
  static Formix<T, E> lazyWhen<T, E>({
    required bool Function(T value) condition,
    required Formix<T, E> Function() factory,
  }) =>
      ConditionalLazyFormix(condition: condition, factory: factory);
}

// Default empty check for common types
bool _defaultIsEmpty<T>(T value) {
  if (value is String) return value.isEmpty;
  if (value is Iterable) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}
