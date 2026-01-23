/// Internationalization (i18n) support for the Formix ecosystem.
///
/// This package provides localization capabilities including:
/// - `ErrorMessageProvider` interface for custom error messages
/// - `LocalizedErrorProvider` for locale-based error messages
/// - Template-based error messages with placeholders
/// - Built-in translations for common languages
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_localization/formix_localization.dart';
///
/// // Define error enum
/// enum ValidationError {
///   required,
///   minLength,
///   email,
/// }
///
/// // Create localized provider
/// final errorProvider = LocalizedErrorProvider<ValidationError>(
///   messages: {
///     Locale('en'): {
///       ValidationError.required: 'This field is required',
///       ValidationError.minLength: 'Must be at least {min} characters',
///       ValidationError.email: 'Invalid email format',
///     },
///     Locale('es'): {
///       ValidationError.required: 'Este campo es obligatorio',
///       ValidationError.minLength: 'Debe tener al menos {min} caracteres',
///       ValidationError.email: 'Formato de correo inválido',
///     },
///   },
/// );
///
/// // Get localized message
/// final message = errorProvider.getMessage(
///   ValidationError.minLength,
///   locale: Locale('es'),
///   params: {'min': 8},
/// );
/// // Result: 'Debe tener al menos 8 caracteres'
/// ```
library formix_localization;

export 'package:formix_core/formix_core.dart';
export 'src/error_message_provider.dart';
export 'src/localized_error_provider.dart';
export 'src/locale.dart';
export 'src/localized_validator.dart';
