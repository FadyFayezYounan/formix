import 'formix.dart';
import 'composite/all_of.dart';
import 'composite/any_of.dart';
import 'composite/cache_strategy.dart';
import 'composite/cached.dart';
import 'composite/chain.dart';
import 'composite/conditional.dart';
import 'composite/lazy.dart';
import 'composite/optional.dart';
import 'composite/transform.dart';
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

  /// Wraps this validator with caching to avoid redundant validations.
  ///
  /// By default, uses an LRU cache with [maxSize] entries.
  /// Alternatively, provide a [ttl] for time-based expiration,
  /// or a custom [strategy].
  ///
  /// ```dart
  /// // LRU cache (default)
  /// final cached = emailRule.cached();
  ///
  /// // TTL cache (5 minute expiration)
  /// final cached = emailRule.cached(ttl: Duration(minutes: 5));
  ///
  /// // Custom strategy
  /// final cached = emailRule.cached(
  ///   strategy: ManualCacheStrategy(),
  /// );
  /// ```
  ///
  /// **Note**: Returns a [Cached] instance with mutable state.
  Cached<T, E> cached({
    CacheStrategy<T, E>? strategy,
    int maxSize = 100,
    Duration? ttl,
  }) =>
      Cached(
        validator: this,
        strategy: strategy ??
            (ttl != null
                ? TtlCacheStrategy(ttl: ttl)
                : LruCacheStrategy(maxSize: maxSize)),
      );

  /// Wraps this validator with lazy evaluation.
  ///
  /// Skips validation if the value hasn't changed since the last call.
  /// Useful for form fields that validate on every rebuild.
  ///
  /// ```dart
  /// final lazy = emailRule.lazy();
  ///
  /// lazy.validate('test'); // Runs validation
  /// lazy.validate('test'); // Returns cached result
  /// lazy.validate('new');  // Runs validation (value changed)
  /// ```
  ///
  /// For complex types, provide a custom [equals] function:
  ///
  /// ```dart
  /// final lazy = userRule.lazy(
  ///   equals: (a, b) => a.id == b.id,
  /// );
  /// ```
  ///
  /// **Note**: Returns a [Lazy] instance with mutable state.
  Lazy<T, E> lazy({bool Function(T a, T b)? equals}) =>
      Lazy(validator: this, equals: equals);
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

  /// Creates a cached validator wrapper.
  ///
  /// ```dart
  /// final cached = Validate.cached<String, String>(
  ///   validator: emailRule,
  ///   strategy: LruCacheStrategy(maxSize: 50),
  /// );
  /// ```
  static Cached<T, E> cached<T, E>({
    required Formix<T, E> validator,
    CacheStrategy<T, E>? strategy,
    int maxSize = 100,
    Duration? ttl,
  }) =>
      Cached(
        validator: validator,
        strategy: strategy ??
            (ttl != null
                ? TtlCacheStrategy(ttl: ttl)
                : LruCacheStrategy(maxSize: maxSize)),
      );

  /// Creates a lazy validator wrapper.
  ///
  /// ```dart
  /// final lazy = Validate.lazy<String, String>(
  ///   validator: emailRule,
  /// );
  /// ```
  static Lazy<T, E> lazy<T, E>({
    required Formix<T, E> validator,
    bool Function(T a, T b)? equals,
  }) =>
      Lazy(validator: validator, equals: equals);
}

// Default empty check for common types
bool _defaultIsEmpty<T>(T value) {
  if (value is String) return value.isEmpty;
  if (value is Iterable) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}
