/// A simple locale representation.
///
/// This is a platform-agnostic locale class that can be used in pure Dart
/// contexts. For Flutter, you can convert to/from `dart:ui` Locale.
///
/// ## Example
///
/// ```dart
/// final locale = Locale('en', 'US');
/// print(locale.languageCode); // 'en'
/// print(locale.countryCode);  // 'US'
/// print(locale.toLanguageTag()); // 'en-US'
/// ```
class Locale {
  /// The language code (e.g., 'en', 'es', 'fr').
  final String languageCode;

  /// The optional country/region code (e.g., 'US', 'GB', 'MX').
  final String? countryCode;

  /// Creates a locale with the given language and optional country code.
  const Locale(this.languageCode, [this.countryCode]);

  /// Creates a locale from a language tag (e.g., 'en-US', 'es-MX').
  factory Locale.fromLanguageTag(String tag) {
    final parts = tag.split(RegExp(r'[-_]'));
    return Locale(
      parts[0].toLowerCase(),
      parts.length > 1 ? parts[1].toUpperCase() : null,
    );
  }

  /// Converts to a BCP 47 language tag.
  String toLanguageTag() {
    if (countryCode == null) return languageCode;
    return '$languageCode-$countryCode';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Locale &&
        other.languageCode == languageCode &&
        other.countryCode == countryCode;
  }

  @override
  int get hashCode => Object.hash(languageCode, countryCode);

  @override
  String toString() => toLanguageTag();
}
