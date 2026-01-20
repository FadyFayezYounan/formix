# Formix PRD

## 1. Executive Summary
Formix is a lean, type-safe validation ecosystem with strong composability and a clean package split (core/string/number/flutter). The core APIs are approachable, but the current design is strictly synchronous and input/output types are locked, which limits transformation and schema-level validation. There are also a few correctness issues (numeric precision, unused MapValue) and doc/implementation mismatches that can confuse adopters.

Key findings and recommendations:
- Fix correctness issues in number rules and MapValue, and enforce immutability of error lists.
- Align Flutter null handling and documentation; add nullable/pass-through options.
- Expand composition primitives to support input mapping and structured schema validation with error paths.
- Introduce async validation and Flutter-friendly async utilities.
- Grow rule coverage via focused packages (datetime, collection).

High-level impact:
- Short-term: predictable behavior and improved trust for production usage.
- Mid-term: broader DX through schema/async features and better Flutter integration.
- Long-term: a scalable ecosystem of rule packages while keeping formix_core small.

## 2. Architecture Review Findings
- Current package separation is clean: formix_core is dependency-free, and formix_string/formix_number/formix_flutter depend only on core.
- No circular dependencies detected; keep this one-way graph as new packages are added.
- Recommended structural changes:
  - Add optional packages: formix_datetime, formix_collection, formix_async.
  - Consider a small formix umbrella package that re-exports core + common rules (non-Flutter) for DX.
  - Keep Flutter adapters isolated in formix_flutter to avoid Flutter dependency leakage.
- Dependency graph improvements:
  - Keep formix_core free of Flutter and rule-pack dependencies.
  - Allow rule packages to be independent (string/number/datetime/etc) with only formix_core as a dependency.
  - If async is added, either keep it in core as optional API or isolate in formix_async.

## 3. Enhancements & New Features (by Phase)

### Phase: Stabilize & Correctness (Priority: Critical)
- Goal: eliminate correctness bugs and align docs with code.
- Impact: predictable validation results, fewer production surprises.

Features/Enhancements:
- Fix maxDecimalPlaces and numeric edge cases
  - Type: Bug Fix
  - Complexity: Medium
  - Dependencies: None
  - Estimated Effort: M
- Make ValidationResult.errors immutable
  - Type: Enhancement
  - Complexity: Low
  - Dependencies: None
  - Estimated Effort: S
- Align Flutter null policy behavior and docs (add NullPolicy.pass or remove docs)
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: None
  - Estimated Effort: M
- Resolve MapValue no-op behavior (deprecate or redesign)
  - Type: Bug Fix / Architecture
  - Complexity: Medium
  - Dependencies: API review
  - Estimated Effort: M
- Expand test coverage for untested composites and edge cases
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: None
  - Estimated Effort: M

### Phase: Schema & Composition (Priority: High)
- Goal: make validation reusable across models and collections.
- Impact: richer DX, fewer custom validators.

Features/Enhancements:
- Input mapping (contramap) for derived validation
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: None
  - Estimated Effort: M
- Schema/object validation with error paths
  - Type: New Feature
  - Complexity: High
  - Dependencies: error model + aggregation
  - Estimated Effort: L/XL
- formix_collection package (list/map/set rules)
  - Type: New Feature
  - Complexity: Medium
  - Dependencies: formix_core
  - Estimated Effort: M
- Error localization utilities (message resolver / error keys)
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: error model
  - Estimated Effort: M

### Phase: Async & Flutter UX (Priority: Medium)
- Goal: support async validation and better Flutter ergonomics.
- Impact: enables server-backed validation and reactive UI patterns.

Features/Enhancements:
- FormixAsync + async composition utilities
  - Type: New Feature
  - Complexity: High
  - Dependencies: core abstractions
  - Estimated Effort: L
- Debounce and cache wrappers
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: FormixAsync
  - Estimated Effort: M
- Flutter async field helpers (FormixFieldController or AsyncFieldValidator)
  - Type: New Feature
  - Complexity: High
  - Dependencies: FormixAsync
  - Estimated Effort: L
- Error aggregation customization in toFieldValidator
  - Type: Enhancement
  - Complexity: Low
  - Dependencies: None
  - Estimated Effort: S

### Phase: Domain Expansion (Priority: Low)
- Goal: broaden rule coverage with focused packages.
- Impact: reduces custom rule reimplementation.

Features/Enhancements:
- formix_datetime package (range, past/future, age, business day)
  - Type: New Feature
  - Complexity: Medium
  - Dependencies: formix_core
  - Estimated Effort: M
- String rules expansion (uuid, ip, phone, slug, credit card, ascii)
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: formix_string
  - Estimated Effort: M
- Number rules expansion (approx equals, multiple-of with tolerance)
  - Type: Enhancement
  - Complexity: Medium
  - Dependencies: formix_number
  - Estimated Effort: M

## 4. Detailed Feature Specifications

### Feature: Async Validation Framework
- Description: Enable asynchronous validations (remote checks, DB lookups) with composable APIs similar to sync validators.
- API Design:
```dart
abstract class FormixAsync<T, E> {
  Future<ValidationResult<T, E>> validateAsync(T value);
}

final uniqueUsername = AsyncRule<String, String>(
  validator: (value) async {
    final available = await api.isAvailable(value);
    return available ? Valid(value) : Invalid('Username taken');
  },
);

final validator = AsyncValidate.all<String, String>([
  AsyncRule.from(StringRules.minLength(3, error: 'Too short')),
  uniqueUsername,
]);
```
- Implementation Notes:
  - Provide async versions of AllOf/AnyOf/Chain/When/Optional.
  - Add adapters (AsyncRule.from) to wrap sync rules.
  - For collect variants, allow parallel validation via Future.wait.
- Testing Strategy:
  - Use fake async validators with controlled delays.
  - Test fail-fast vs collect and cancellation behavior.
- Migration Path:
  - Additive; no breaking changes to sync APIs.

### Feature: Schema/Object Validation with Error Paths
- Description: Validate complex models with field-level errors and structured paths.
- API Design:
```dart
final userSchema = Schema<User, UserError>({
  'email': Field((u) => u.email, StringRules.email(error: UserError.email)),
  'age': Field((u) => u.age, NumberRules.range(18, 120, error: UserError.age)),
});

final result = userSchema.validate(user);
// InvalidAll([PathError(path: 'email', error: UserError.email), ...])
```
- Implementation Notes:
  - Introduce PathError<E> with path and error.
  - Support nested schemas and list indexing (e.g., addresses[0].zip).
  - Provide Schema.collect() vs fail-fast behavior.
- Testing Strategy:
  - Validate single and nested objects; ensure correct error paths.
- Migration Path:
  - Additive; no breaking changes.

### Feature: Input Mapping (contramap) + Transform Cleanup
- Description: Reuse validators on derived values (e.g., validate User.email using StringRules.email).
- API Design:
```dart
extension FormixContramap<T, E> on Formix<T, E> {
  Formix<R, E> contramap<R>(T Function(R value) map);
}

final emailValidator = StringRules.email(error: 'Invalid');
final userEmailValidator = emailValidator.contramap<User>((u) => u.email);
```
- Implementation Notes:
  - Implement as a lightweight wrapper that maps input before validation.
  - Deprecate MapValue or replace it with contramap to avoid no-op semantics.
  - Consider renaming Transform to mapInput for clarity.
- Testing Strategy:
  - Validate mapped values and ensure errors are preserved.
- Migration Path:
  - Deprecate MapValue in 0.2; remove in 0.3 with migration guide.

### Feature: Flutter Null Handling + Error Aggregation
- Description: Support nullable field validators and customizable error selection.
- API Design:
```dart
TextFormField(
  validator: validator.toFieldValidator(
    nullPolicy: NullPolicy.pass(),
    errorSelector: (errors) => errors.join(', '),
  ),
);
```
- Implementation Notes:
  - Add NullPolicy.pass() and a Formix<String?, E> extension.
  - Add errorSelector to choose how InvalidAll is displayed.
- Testing Strategy:
  - Widget tests for null policies and custom error selectors.
- Migration Path:
  - Additive; update docs to match behavior.

## 5. Code Quality Improvements
- Refactoring Opportunities: fix/remove MapValue (packages/formix_core/lib/src/composite/transform.dart), unify error formatting in packages/formix_flutter/lib/src/field_validator.dart, and make ValidationResult errors unmodifiable.
- Testing Gaps: missing coverage for AnyOfCollect, WhenElse, WhenNot, OptionalNullable, Transform, Recover, Tap, MapError, and numeric edge cases (maxDecimalPlaces, NaN/Infinity).
- Documentation: update README examples for Validate.when and Flutter NullPolicy, add examples for OptionalNullable and Transform.
- Performance: avoid double.toString() for decimal-place checks and prefer math/tolerance or Decimal for currency.

## 6. Priority Matrix
| Feature | Impact | Effort | Priority | Phase |
|--------|--------|--------|----------|-------|
| Fix numeric precision rules | High | M | Critical | Stabilize & Correctness |
| NullPolicy pass + errorSelector | High | M | Critical | Stabilize & Correctness |
| Resolve MapValue no-op | Medium | M | Critical | Stabilize & Correctness |
| Expand tests + doc parity | Medium | M | High | Stabilize & Correctness |
| Schema/object validation | High | L/XL | High | Schema & Composition |
| Input mapping (contramap) | High | M | High | Schema & Composition |
| Async validation core | High | L | Medium | Async & Flutter UX |
| Flutter async helpers | Medium | L | Medium | Async & Flutter UX |
| Additional rule packages | Medium | M | Low | Domain Expansion |

## 7. Migration & Rollout Strategy
- Breaking changes: avoid breaking sync APIs; if MapValue is removed or renamed, deprecate first and provide a migration guide.
- Deprecation timeline:
  - 0.2.x: add contramap, add nullable/null policy features, mark MapValue deprecated.
  - 0.3.x: remove deprecated APIs, finalize async and schema additions.
- Communication plan: publish upgrade guides, changelog highlights, and code examples for each release.
- Version strategy: since this is 0.x, treat minor bumps as potentially breaking and clearly mark them; target 1.0 after async + schema stabilization.
