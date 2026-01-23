# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-01-23

### Added

- Initial release of `formix_validators`
- **StringRules** - String validation rules:
  - `required`, `trimmedNotEmpty`
  - `minLength`, `maxLength`, `lengthRange`
  - `email`, `url`, `uuid`, `creditCard`
  - `matches`, `startsWith`, `endsWith`, `contains`
  - `equals`, `equalsIgnoreCase`
  - `hasUppercase`, `hasLowercase`, `hasDigit`, `hasSpecialChar`
  - `digitsOnly`, `alphaOnly`, `alphanumeric`
- **NumberRules** - Numeric validation rules:
  - `min`, `max`, `range`
  - `greaterThan`, `lessThan`
  - `positive`, `negative`, `nonNegative`, `nonPositive`
  - `integer`, `decimal`
  - `multipleOf`, `precision`
- **DateRules** - Date/time validation rules:
  - `past`, `future`, `pastOrToday`, `futureOrToday`
  - `before`, `after`, `between`
  - `age`, `minimumAge`, `maximumAge`
  - `weekday`, `weekend`, `businessDay`
- **CollectionRules** - Collection validation rules:
  - `minLength`, `maxLength`, `lengthRange`
  - `notEmpty`, `unique`
  - `contains`, `containsAll`, `containsAny`
  - `every`, `any`
- **PhoneRules** - Phone number validation rules:
  - `e164` - International E.164 format
  - `usPhone` - US phone number format
  - `custom` - Custom phone patterns
- **FileRules** - File validation rules:
  - `maxSize`, `minSize`, `sizeRange`
  - `extension`, `extensions`
  - `mimeType`, `imageOnly`, `documentOnly`
