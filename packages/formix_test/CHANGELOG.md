# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-01-23

### Added

- Initial release of `formix_test`
- **Custom Matchers**:
  - `isValid()` - Match valid validation results
  - `isInvalid()` - Match invalid validation results
  - `hasError(error)` - Match specific error
  - `hasErrorWhere(predicate)` - Match error with predicate
  - `hasErrorCount(count)` - Match error count
  - `hasValidValue(value)` - Match valid value
- **MockValidator**:
  - `MockValidator<T, E>` - Create mock validators
  - `whenValid(values)` - Configure valid inputs
  - `whenInvalid(values, error)` - Configure invalid inputs
- **Test Helpers**:
  - `testValidator()` - Run validator against multiple test cases
  - `expectValid()` - Assert valid result
  - `expectInvalid()` - Assert invalid result
