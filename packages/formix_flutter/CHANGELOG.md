# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-01-23

### Added

- Initial release of `formix_flutter`
- **FieldValidator Extension**:
  - `toFieldValidator()` - Convert Formix validators to Flutter's `FormFieldValidator`
  - Support for custom error formatters
  - Configurable null handling with `NullPolicy`
- **NullPolicy**:
  - `NullPolicy.skip` - Skip validation for null values (returns null)
  - `NullPolicy.defaultValue(value)` - Use default value for null inputs
  - `NullPolicy.error(error)` - Return error for null inputs
- **DebouncedValidator**:
  - Built-in debouncing for expensive async validators
  - Configurable debounce duration
- Re-exports `formix_core` for convenience
