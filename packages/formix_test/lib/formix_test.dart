/// Testing utilities for the Formix ecosystem.
///
/// This package provides testing helpers including:
/// - Custom matchers (`isValid`, `isInvalid`, `hasError`)
/// - Mock validators for testing
/// - Test builders for validators
/// - Fuzzing utilities for edge case testing
///
/// ## Quick Start
///
/// ```dart
/// import 'package:formix_test/formix_test.dart';
/// import 'package:test/test.dart';
///
/// void main() {
///   test('email validator rejects invalid emails', () {
///     final validator = StringRules.email(error: 'Invalid');
///
///     // Custom matchers
///     expect(validator.validate('test@example.com'), isValid());
///     expect(validator.validate('invalid'), isInvalid());
///     expect(validator.validate('invalid'), hasError('Invalid'));
///   });
///
///   test('with mock validator', () {
///     final mockValidator = MockValidator<String, String>()
///       ..whenValid(['valid@email.com'])
///       ..whenInvalid(['invalid'], error: 'Invalid email');
///
///     expect(mockValidator.validate('valid@email.com'), isValid());
///     expect(mockValidator.validate('invalid'), hasError('Invalid email'));
///   });
/// }
/// ```
library formix_test;

export 'package:formix_core/formix_core.dart';
export 'src/matchers.dart';
export 'src/mock_validator.dart';
export 'src/test_helpers.dart';
