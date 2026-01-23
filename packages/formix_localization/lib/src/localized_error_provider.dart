import 'error_message_provider.dart';
import 'locale.dart';

/// A localized error message provider with support for multiple locales.
///
/// ## Example
///
/// ```dart
/// final provider = LocalizedErrorProvider<ValidationError>(
///   messages: {
///     Locale('en'): {
///       ValidationError.required: 'This field is required',
///       ValidationError.minLength: 'Must be at least {min} characters',
///     },
///     Locale('es'): {
///       ValidationError.required: 'Este campo es obligatorio',
///       ValidationError.minLength: 'Debe tener al menos {min} caracteres',
///     },
///   },
///   defaultLocale: Locale('en'),
/// );
///
/// // Get message in Spanish
/// final message = provider.getMessage(
///   ValidationError.minLength,
///   locale: Locale('es'),
///   params: {'min': 8},
/// );
/// ```
class LocalizedErrorProvider<E> implements ErrorMessageProvider<E> {
  /// Messages for each locale.
  final Map<Locale, Map<E, String>> messages;

  /// The default locale to use when requested locale is not available.
  final Locale defaultLocale;

  /// Fallback message when error is not found in any locale.
  final String fallbackMessage;

  /// Creates a localized error provider.
  ///
  /// - [messages]: Map of locale to error messages.
  /// - [defaultLocale]: Default locale for fallback (default: 'en').
  /// - [fallbackMessage]: Message when error not found (default: 'Validation error').
  LocalizedErrorProvider({
    required this.messages,
    this.defaultLocale = const Locale('en'),
    this.fallbackMessage = 'Validation error',
  });

  @override
  String getMessage(
    E error, {
    Locale? locale,
    Map<String, dynamic>? params,
  }) {
    final effectiveLocale = locale ?? defaultLocale;

    // Try exact locale match
    var template = messages[effectiveLocale]?[error];

    // Try language-only match
    if (template == null && effectiveLocale.countryCode != null) {
      final languageOnlyLocale = Locale(effectiveLocale.languageCode);
      template = messages[languageOnlyLocale]?[error];
    }

    // Try default locale
    if (template == null && effectiveLocale != defaultLocale) {
      template = messages[defaultLocale]?[error];
    }

    // Use fallback
    template ??= fallbackMessage;

    return _interpolate(template, params);
  }

  String _interpolate(String template, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return template;

    var result = template;
    for (final entry in params.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value.toString());
    }
    return result;
  }

  /// Gets all supported locales.
  Set<Locale> get supportedLocales => messages.keys.toSet();

  /// Checks if a locale is supported.
  bool supportsLocale(Locale locale) {
    if (messages.containsKey(locale)) return true;
    if (locale.countryCode != null) {
      return messages.containsKey(Locale(locale.languageCode));
    }
    return false;
  }

  /// Adds messages for a new locale.
  LocalizedErrorProvider<E> withLocale(Locale locale, Map<E, String> newMessages) {
    return LocalizedErrorProvider(
      messages: {...messages, locale: newMessages},
      defaultLocale: defaultLocale,
      fallbackMessage: fallbackMessage,
    );
  }
}
