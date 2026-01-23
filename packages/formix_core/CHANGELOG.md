# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-01-23

### Added

- Initial release of `formix_core`
- `Formix<T, E>` - Base abstraction for all validators
- `ValidationResult<T, E>` - Sealed class with `Valid`, `Invalid`, and `InvalidAll` variants
- `Rule<T, E>` - Single validation rule abstraction
- `PredicateRule<T, E>` - Create rules from simple predicates
- `FunctionRule<T, E>` - Create rules from validation functions
- Composition utilities:
  - `AllOf` - Validate all rules (AND logic)
  - `AnyOf` - Validate any rule (OR logic)
  - `Chain` - Sequential validation with short-circuit
  - `Conditional` - Conditional validation
  - `Optional` - Skip validation for null values
  - `Transform` - Transform input before validation
- Caching utilities:
  - `CachedFormix` - Cache validation results
  - `LazyFormix` - Lazy validator initialization
  - `LruCachedFormix` - LRU cache for validation results
- Extension methods for fluent API:
  - `.andThen()` - Chain validators
  - `.when()` - Conditional validation
  - `.optional()` - Make validators optional
  - `.cached()` - Add caching
  - `.lruCached()` - Add LRU caching
- `ErrorMessageFormatter` - Format error messages with context
