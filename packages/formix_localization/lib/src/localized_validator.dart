import 'package:formix_core/formix_core.dart';
import 'error_message_provider.dart';
import 'locale.dart';

/// Extension to add localization support to validators.
extension LocalizedFormixExtension<T, E> on Formix<T, E> {
  /// Creates a localized version of this validator.
  ///
  /// The localized validator converts error values to localized strings
  /// using the provided [ErrorMessageProvider].
  ///
  /// ## Example
  ///
  /// ```dart
  /// final validator = StringRules.required(error: ValidationError.required);
  /// final localized = validator.localized(errorProvider);
  ///
  /// // Now errors are strings from the provider
  /// final result = localized.validate('', locale: Locale('es'));
  /// // result.errorOrNull == 'Este campo es obligatorio'
  /// ```
  LocalizedValidator<T, E> localized(ErrorMessageProvider<E> provider) {
    return LocalizedValidator(this, provider);
  }
}

/// A validator wrapper that localizes error messages.
///
/// ## Example
///
/// ```dart
/// final baseValidator = StringRules.required(error: ValidationError.required);
/// final localizedValidator = LocalizedValidator(baseValidator, errorProvider);
///
/// final result = localizedValidator.validate('', locale: Locale('es'));
/// print(result.localizedError); // 'Este campo es obligatorio'
/// ```
class LocalizedValidator<T, E> {
  /// The underlying validator.
  final Formix<T, E> validator;

  /// The error message provider.
  final ErrorMessageProvider<E> provider;

  /// Creates a localized validator.
  LocalizedValidator(this.validator, this.provider);

  /// Validates the value and returns a localized result.
  LocalizedValidationResult<T, E> validate(
    T value, {
    Locale? locale,
    Map<String, dynamic>? params,
  }) {
    final result = validator.validate(value);
    return LocalizedValidationResult(result, provider, locale, params);
  }
}

/// A validation result with localized error messages.
class LocalizedValidationResult<T, E> {
  /// The original validation result.
  final ValidationResult<T, E> result;

  /// The error message provider.
  final ErrorMessageProvider<E> provider;

  /// The locale for error messages.
  final Locale? locale;

  /// Parameters for message interpolation.
  final Map<String, dynamic>? params;

  /// Creates a localized validation result.
  LocalizedValidationResult(this.result, this.provider, this.locale, this.params);

  /// Whether the result is valid.
  bool get isValid => result.isValid;

  /// Whether the result is invalid.
  bool get isInvalid => result.isInvalid;

  /// The validated value, if valid.
  T? get valueOrNull => result.valueOrNull;

  /// The original error, if invalid.
  E? get errorOrNull => result.errorOrNull;

  /// All original errors.
  List<E> get errors => result.errors;

  /// The localized error message, if invalid.
  String? get localizedError {
    final error = errorOrNull;
    if (error == null) return null;
    return provider.getMessage(error, locale: locale, params: params);
  }

  /// All localized error messages.
  List<String> get localizedErrors {
    return errors
        .map((e) => provider.getMessage(e, locale: locale, params: params))
        .toList();
  }
}
