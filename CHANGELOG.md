# Changelog

All notable changes to the Formix project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.0] - 2026-01-21

### ✨ Added

#### formix_core
- **Complete Async Validation Infrastructure**
  - `AsyncFormix<T, E>` - Base class for all async validators returning `Future<ValidationResult<T, E>>`
  - `AsyncPredicateRule<T, E>` - Boolean async predicates with automatic error handling
  - `AsyncFunctionRule<T, E>` - Custom async validation logic
  
- **Async Composite Validators**
  - `AsyncAllOf<T, E>` - Parallel AND validation with fail-fast behavior
  - `AsyncAllOfCollect<T, E>` - Parallel AND validation collecting all errors
  - `AsyncAnyOf<T, E>` - Parallel OR validation with optional fallback error
  - `AsyncAnyOfCollect<T, E>` - Parallel OR validation collecting all errors
  - `AsyncChain<T, E>` - Sequential async validation (stops on first failure)
  
- **Async Extensions for Fluent Composition**
  - `.andThen()` - Chain async validators sequentially
  - `.withTimeout()` - Add timeout protection with custom error
  - `.debounce()` - Delay validation until input stabilizes (great for search/autocomplete)
  - `.mapError()` - Transform async error types
  - `.toAsync()` - Convert sync validators to async (bridge pattern for mixed validation)

#### formix_string
- **AsyncStringRules - Common Async Validation Patterns**
  - `unique()` - Check uniqueness against data sources (DB/API) for username/email availability
  - `serverValidate()` - Server-side validation with null = valid convention
  - `matchesAsync()` - Dynamic pattern matching with runtime-fetched patterns
  - `notInBlacklist()` - Async blacklist checking with optional normalization
  - `inWhitelist()` - Async whitelist validation with optional normalization
  - `dynamicLength()` - Length validation against dynamic constraints

### 📊 Test Coverage
- 27 new tests for async core validators (100% coverage)
- 19 new tests for AsyncStringRules (100% coverage)
- **Total test count: 200 tests** (83 core + 32 number + 73 string + 12 flutter)
- All tests passing ✅

## [0.2.0] - 2026-01-20

### ✨ Added

#### formix_string
- **`emailStrict()`** - RFC 5322 compliant email validation for stricter email validation
- **`urlWithScheme()`** - URL validation with customizable allowed schemes (defaults to http/https)
- **`urlRelative()`** - Validation for relative URLs (paths without schemes)
- **`hasSpecialCharCustom()`** - Custom special character validation with configurable patterns
- Extended special character set in `hasSpecialChar()` to include: `! @ # $ % ^ & * ( ) - _ = + [ ] { } ; ' : " \ | , . < > / ? \` ~`

#### formix_core
- Comprehensive test coverage for `Transform`, `Recover`, `Tap`, and `MapError` validators
- Additional edge case tests for `AnyOf` validator
- Improved error handling in `AnyOf` with proper null safety

### 🔧 Fixed

#### formix_core
- **BREAKING:** Removed broken `MapValue` class - it was defined but didn't actually transform values
  - **Migration:** Use `Transform` instead for value transformation
- Fixed unsafe cast in `AnyOf` validator when `fallbackError` is null
  - Now properly handles null cases and throws descriptive `StateError` if no error is available
  - Uses local variable to avoid Dart field promotion issues in older versions

### 📚 Documentation

- Added comprehensive [Architecture Documentation](docs/ARCHITECTURE.md) covering:
  - Core principles and design decisions
  - Package structure and responsibilities
  - Complete type hierarchy diagrams
  - Detailed component documentation
  - Extension points and customization guides
  - Performance considerations
  - Migration guide from 0.1.x
  - Future roadmap (Phase 2+)
- Enhanced README with architecture guide link
- Improved API documentation with better examples and "when to use" guidance

### 🧪 Testing

- Increased test coverage to >90% across all core packages
- Added comprehensive tests for:
  - Transform validator (all transformation scenarios)
  - Recover validator (error recovery flows)
  - Tap validator (side effects)
  - MapError validator (error type mapping)
  - AnyOf edge cases (empty validators, null handling)
  - New string rules (emailStrict, URL variants, custom patterns)

### 📦 Internal

- Better code organization and consistency
- Improved null safety across the codebase
- Enhanced type safety in composite validators

---

## [0.1.0] - Initial Release

### Added

- Core validation engine (`formix_core`)
  - Base `Formix` abstraction
  - Sealed `ValidationResult` types (Valid, Invalid, InvalidAll)
  - Rule implementations (PredicateRule, FunctionRule)
  - Composite validators (AllOf, AnyOf, Chain, When, Optional, Transform)
  - Fluent API through extensions

- String validation (`formix_string`)
  - Basic string rules (required, minLength, maxLength, lengthRange)
  - Email and URL validation
  - Pattern matching (matches, startsWith, endsWith, contains)
  - Character type validation (digits, alpha, alphanumeric)
  - Password strength helpers (hasUppercase, hasLowercase, hasDigit, hasSpecialChar)

- Number validation (`formix_number`)
  - Range validation (min, max, between)
  - Sign validation (positive, negative, nonNegative, nonPositive)
  - Precision validation (maxDecimalPlaces)
  - Divisibility checks (divisibleBy)

- Flutter integration (`formix_flutter`)
  - `toFieldValidator()` extension for TextFormField integration
  - `NullPolicy` for null handling strategies
  - Error formatting support

---

## Migration Guides

### Migrating from 0.1.x to 0.2.x

#### Breaking Changes

**MapValue Removed**

The `MapValue` class has been removed as it didn't actually transform values despite its name.

```dart
// ❌ Old (0.1.x) - Don't use
final old = MapValue<String, String, String>(
  validator: trimRule,
  mapper: (value) => value.toLowerCase(),
);

// ✅ New (0.2.x) - Use Transform for actual transformation
final new = Transform<String, String, String>(
  transform: (value) => value.toLowerCase(),
  onNull: 'Invalid',
  then: trimRule,
);

// ✅ Or compose validators directly
final composed = trimRule.andThen(lowercaseRule);
```

#### New Features to Adopt

**Enhanced Email Validation**

```dart
// Standard validation (suitable for most cases)
StringRules.email(error: 'Invalid email')

// Strict RFC 5322 compliance (recommended for production)
StringRules.emailStrict(error: 'Invalid email')
```

**Enhanced URL Validation**

```dart
// Standard - requires scheme and authority
StringRules.url(error: 'Invalid URL')

// Custom schemes
StringRules.urlWithScheme(
  error: 'Invalid URL',
  allowedSchemes: ['http', 'https', 'ftp'],
)

// Relative URLs (paths)
StringRules.urlRelative(error: 'Invalid path')
```

**Custom Special Characters**

```dart
// Default - extended character set
StringRules.hasSpecialChar(error: 'Need special char')

// Custom pattern
StringRules.hasSpecialCharCustom(
  pattern: r'[!@#$]',
  error: 'Must contain !, @, #, or $',
)
```

---

## Roadmap

### Phase 2 (v0.3.0) - Async Validation Support
- Async validator infrastructure
- Server-side validation
- Uniqueness checks
- Debounced validation
- Loading states

### Phase 3 (v0.4.0) - Form-Level State Management
- FormixController
- Field registration
- Cross-field validation
- Form-level validation
- State management integration

### Phase 4 (v0.5.0) - Advanced Features
- i18n support
- Custom error aggregation
- Validation profiles
- Performance optimizations

See [PRD.md](PRD.md) for complete roadmap details.
