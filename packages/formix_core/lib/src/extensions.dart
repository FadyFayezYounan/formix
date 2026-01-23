import 'formix.dart';
import 'composite/all_of.dart';
import 'composite/any_of.dart';
import 'composite/chain.dart';
import 'composite/conditional.dart';
import 'composite/optional.dart';
import 'composite/transform.dart';
import 'caching/caching.dart';
import 'error_message_formatter.dart';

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

  /// Maps errors to user-facing messages using [formatter].
  ///
  /// This is a convenience wrapper around [mapError] for structured
  /// formatter classes.
  ///
  /// ```dart
  /// final validator = authRule.withMessageFormatter(const AuthErrorFormatter());
  /// final result = validator.validate('');
  /// // result.errorOrNull == 'Email is required'
  /// ```
  Formix<T, String> withMessageFormatter(ErrorMessageFormatter<E> formatter) =>
      mapError(formatter.format);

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
  /// final cached = emailRule.cached();
  ///
  /// cached.validate('test@example.com'); // Computed
  /// cached.validate('test@example.com'); // Cached!
  /// cached.validate('other@example.com'); // Computed
  /// ```
  ///
  /// This is ideal for form fields that validate on every keystroke.
  ///
  /// **Note**: Returns a [CachedFormix] instance with mutable state.
  CachedFormix<T, E> cached() => CachedFormix(this);

  /// Wraps this validator with LRU (Least Recently Used) caching.
  ///
  /// Maintains a cache of the most recently validated values.
  /// When the cache reaches [maxSize], the least recently used entry is evicted.
  ///
  /// ```dart
  /// final cached = emailRule.lruCached(maxSize: 10);
  ///
  /// cached.validate('a@example.com'); // Computed, cached
  /// cached.validate('b@example.com'); // Computed, cached
  /// cached.validate('a@example.com'); // Cache hit!
  /// ```
  ///
  /// Useful for autocomplete fields or dropdowns with multiple values.
  ///
  /// **Note**: Returns a [LruCachedFormix] instance with mutable state.
  LruCachedFormix<T, E> lruCached({int maxSize = 10}) =>
      LruCachedFormix(this, maxSize: maxSize);

  /// Creates a lazy validator that defers instantiation until first use.
  ///
  /// Note: This wraps the current validator. For deferred construction,
  /// use `Validate.lazy(() => expensiveValidator())` instead.
  ///
  /// ```dart
  /// final lazy = emailRule.lazy();
  ///
  /// lazy.validate('test'); // Runs validation
  /// lazy.validate('test'); // Runs validation (no caching)
  /// ```
  ///
  /// For caching behavior, use [cached] or [lruCached] instead.
  LazyFormix<T, E> lazy() => LazyFormix(() => this);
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

  /// Creates a single-value cached validator wrapper.
  ///
  /// ```dart
  /// final cached = Validate.cached<String, String>(emailRule);
  ///
  /// cached.validate('test@example.com'); // Computed
  /// cached.validate('test@example.com'); // Cached!
  /// ```
  static CachedFormix<T, E> cached<T, E>(Formix<T, E> validator) =>
      CachedFormix(validator);

  /// Creates an LRU cached validator wrapper.
  ///
  /// ```dart
  /// final cached = Validate.lruCached<String, String>(
  ///   emailRule,
  ///   maxSize: 20,
  /// );
  /// ```
  static LruCachedFormix<T, E> lruCached<T, E>(
    Formix<T, E> validator, {
    int maxSize = 10,
  }) =>
      LruCachedFormix(validator, maxSize: maxSize);

  /// Creates a lazy validator that defers instantiation until first use.
  ///
  /// ```dart
  /// final lazy = Validate.lazy<String, String>(
  ///   () => expensiveValidator(),
  /// );
  /// ```
  static LazyFormix<T, E> lazy<T, E>(Formix<T, E> Function() factory) =>
      LazyFormix(factory);
}

// Default empty check for common types
bool _defaultIsEmpty<T>(T value) {
  if (value is String) return value.isEmpty;
  if (value is Iterable) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}
