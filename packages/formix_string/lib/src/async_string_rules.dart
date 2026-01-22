import 'package:formix_core/formix_core.dart';

/// Factory class for creating async string validation rules.
///
/// Provides common asynchronous validation patterns for strings,
/// such as uniqueness checks and server-side validation.
///
/// ## Example with Uniqueness Check
///
/// ```dart
/// final emailUniqueRule = AsyncStringRules.unique<String>(
///   checkUnique: (email) async {
///     final response = await http.get('/api/check-email?email=$email');
///     return response.statusCode == 404; // 404 means available
///   },
///   error: 'Email already taken',
/// );
/// ```
///
/// ## Example with Server Validation
///
/// ```dart
/// final passwordStrengthRule = AsyncStringRules.serverValidate<String>(
///   validate: (password) async {
///     final response = await http.post('/api/validate-password',
///       body: {'password': password},
///     );
///     if (response.statusCode != 200) {
///       return 'Password does not meet requirements';
///     }
///     return null; // null means valid
///   },
/// );
/// ```
abstract final class AsyncStringRules {
  /// Validates that a string value is unique according to an async check.
  ///
  /// Common use cases:
  /// - Checking if username is available
  /// - Checking if email is not already registered
  /// - Validating unique identifiers
  ///
  /// ## Example
  ///
  /// ```dart
  /// final usernameRule = AsyncStringRules.unique<String>(
  ///   checkUnique: (username) async {
  ///     final users = await database.query('SELECT * FROM users WHERE username = ?', [username]);
  ///     return users.isEmpty;
  ///   },
  ///   error: 'Username already taken',
  /// );
  ///
  /// final result = await usernameRule.validate('john_doe');
  /// ```
  ///
  /// ## Performance Tip
  ///
  /// Consider using [debounce] extension to avoid excessive API calls:
  ///
  /// ```dart
  /// final debouncedRule = usernameRule.debounce(Duration(milliseconds: 500));
  /// ```
  static AsyncRule<String, E> unique<E>({
    required Future<bool> Function(String value) checkUnique,
    required E error,
  }) =>
      AsyncPredicateRule(
        predicate: checkUnique,
        error: error,
      );

  /// Validates a string using server-side validation logic.
  ///
  /// The validation function should return:
  /// - `null` or an error of type `E?` if validation succeeds
  /// - An error value if validation fails
  ///
  /// ## Example
  ///
  /// ```dart
  /// final passwordRule = AsyncStringRules.serverValidate<String>(
  ///   validate: (password) async {
  ///     final response = await http.post('/api/validate-password',
  ///       body: {'password': password},
  ///     );
  ///
  ///     if (response.statusCode == 200) {
  ///       return null; // Valid
  ///     }
  ///
  ///     final data = jsonDecode(response.body);
  ///     return data['error'] ?? 'Invalid password';
  ///   },
  /// );
  /// ```
  ///
  /// ## Advanced Example with Multiple Errors
  ///
  /// ```dart
  /// enum PasswordError { tooWeak, breached, invalid }
  ///
  /// final passwordRule = AsyncStringRules.serverValidate<PasswordError>(
  ///   validate: (password) async {
  ///     final response = await http.post('/api/validate-password',
  ///       body: {'password': password},
  ///     );
  ///
  ///     final data = jsonDecode(response.body);
  ///     if (data['score'] < 3) return PasswordError.tooWeak;
  ///     if (data['breached']) return PasswordError.breached;
  ///     return null;
  ///   },
  /// );
  /// ```
  static AsyncRule<String, E> serverValidate<E>({
    required Future<E?> Function(String value) validate,
  }) =>
      AsyncFunctionRule(
        validator: (value) async {
          final error = await validate(value);
          return error == null ? Valid(value) : Invalid(error);
        },
      );

  /// Validates that a string matches a pattern checked asynchronously.
  ///
  /// Useful for validating against dynamic patterns loaded from a server
  /// or database.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final domainRule = AsyncStringRules.matchesAsync<String>(
  ///   getPattern: () async {
  ///     final config = await api.getConfig();
  ///     return RegExp(config.allowedDomains);
  ///   },
  ///   error: 'Invalid domain',
  /// );
  /// ```
  static AsyncRule<String, E> matchesAsync<E>({
    required Future<RegExp> Function() getPattern,
    required E error,
  }) =>
      AsyncFunctionRule(
        validator: (value) async {
          final pattern = await getPattern();
          return pattern.hasMatch(value) ? Valid(value) : Invalid(error);
        },
      );

  /// Validates against a blacklist loaded asynchronously.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final emailRule = AsyncStringRules.notInBlacklist<String>(
  ///   getBlacklist: () async {
  ///     final response = await http.get('/api/blacklisted-domains');
  ///     return jsonDecode(response.body).cast<String>();
  ///   },
  ///   error: 'This domain is not allowed',
  ///   normalize: (email) => email.split('@').last.toLowerCase(),
  /// );
  /// ```
  static AsyncRule<String, E> notInBlacklist<E>({
    required Future<List<String>> Function() getBlacklist,
    required E error,
    String Function(String value)? normalize,
  }) =>
      AsyncFunctionRule(
        validator: (value) async {
          final blacklist = await getBlacklist();
          final normalizedValue = normalize?.call(value) ?? value;
          final isBlacklisted = blacklist.contains(normalizedValue);
          return isBlacklisted ? Invalid(error) : Valid(value);
        },
      );

  /// Validates against a whitelist loaded asynchronously.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final inviteCodeRule = AsyncStringRules.inWhitelist<String>(
  ///   getWhitelist: () async {
  ///     final codes = await database.query('SELECT code FROM invite_codes');
  ///     return codes.map((c) => c['code'] as String).toList();
  ///   },
  ///   error: 'Invalid invite code',
  /// );
  /// ```
  static AsyncRule<String, E> inWhitelist<E>({
    required Future<List<String>> Function() getWhitelist,
    required E error,
    String Function(String value)? normalize,
  }) =>
      AsyncFunctionRule(
        validator: (value) async {
          final whitelist = await getWhitelist();
          final normalizedValue = normalize?.call(value) ?? value;
          final isWhitelisted = whitelist.contains(normalizedValue);
          return isWhitelisted ? Valid(value) : Invalid(error);
        },
      );

  /// Validates string length against dynamic constraints.
  ///
  /// Useful when length requirements are stored in configuration.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final passwordRule = AsyncStringRules.dynamicLength<String>(
  ///   getConstraints: () async {
  ///     final config = await api.getPasswordPolicy();
  ///     return (min: config.minLength, max: config.maxLength);
  ///   },
  ///   error: 'Password length does not meet requirements',
  /// );
  /// ```
  static AsyncRule<String, E> dynamicLength<E>({
    required Future<({int min, int max})> Function() getConstraints,
    required E error,
  }) =>
      AsyncFunctionRule(
        validator: (value) async {
          final constraints = await getConstraints();
          final length = value.length;
          final isValid =
              length >= constraints.min && length <= constraints.max;
          return isValid ? Valid(value) : Invalid(error);
        },
      );
}
