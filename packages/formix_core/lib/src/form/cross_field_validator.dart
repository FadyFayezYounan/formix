import '../formix.dart';
import '../validation_result.dart';

/// Validates a value based on other field values in a form
///
/// This is useful for validation rules that depend on multiple fields,
/// such as password confirmation, date ranges, or conditional requirements.
///
/// Example:
/// ```dart
/// final passwordConfirm = CrossFieldValidator<String, String>(
///   validator: (value, context) {
///     final password = context['password'] as String?;
///     if (password != null && value != password) {
///       return Invalid('Passwords do not match');
///     }
///     return Valid(value);
///   },
/// );
/// ```
class CrossFieldValidator<T, E> extends Formix<T, E> {
  /// The validation function that receives the current value and all form values
  final ValidationResult<T, E> Function(T value, Map<String, dynamic> context)
      validator;

  /// Creates a cross-field validator
  const CrossFieldValidator({
    required this.validator,
  });

  @override
  ValidationResult<T, E> validate(T value) {
    // When used standalone, context is empty
    return validator(value, {});
  }

  /// Validate with context from other fields
  ValidationResult<T, E> validateWithContext(
    T value,
    Map<String, dynamic> context,
  ) {
    return validator(value, context);
  }
}

/// A rule that validates based on the entire form state
///
/// Unlike CrossFieldValidator which validates a single field with context,
/// FormRule validates the entire form and can return errors for any field.
///
/// Example:
/// ```dart
/// final atLeastOneContact = FormRule<String>(
///   validator: (values) {
///     final hasEmail = values['email']?.toString().isNotEmpty ?? false;
///     final hasPhone = values['phone']?.toString().isNotEmpty ?? false;
///
///     if (!hasEmail && !hasPhone) {
///       return {'email': 'Provide at least one contact method'};
///     }
///     return null;
///   },
/// );
/// ```
class FormRule<E> {
  /// The validation function that receives all form values
  /// Returns null if valid, or a map of field names to errors if invalid
  final Map<String, E>? Function(Map<String, dynamic> values) validator;

  const FormRule({
    required this.validator,
  });

  /// Validate the entire form
  Map<String, E>? validate(Map<String, dynamic> values) {
    return validator(values);
  }
}

/// Collection of common form-level validation rules
class FormRules {
  FormRules._();

  /// At least one of the specified fields must have a non-null/non-empty value
  ///
  /// Example:
  /// ```dart
  /// final rule = FormRules.atLeastOne<String>(
  ///   ['email', 'phone'],
  ///   'Provide at least one contact method',
  /// );
  /// ```
  static FormRule<E> atLeastOne<E>(List<String> fields, E error) {
    return FormRule<E>(
      validator: (values) {
        final hasValue = fields.any((field) {
          final value = values[field];
          if (value == null) return false;
          if (value is String) return value.isNotEmpty;
          return true;
        });

        if (!hasValue) {
          // Return error for all specified fields
          return Map.fromEntries(
            fields.map((field) => MapEntry(field, error)),
          );
        }
        return null;
      },
    );
  }

  /// All specified fields must have the same value
  ///
  /// Example:
  /// ```dart
  /// final rule = FormRules.allEqual<String>(
  ///   ['password', 'confirmPassword'],
  ///   'Passwords must match',
  /// );
  /// ```
  static FormRule<E> allEqual<E>(List<String> fields, E error) {
    return FormRule<E>(
      validator: (values) {
        if (fields.length < 2) return null;

        final firstValue = values[fields.first];
        final allMatch = fields.skip(1).every((field) {
          return values[field] == firstValue;
        });

        if (!allMatch) {
          // Return error for all fields except the first one
          return Map.fromEntries(
            fields.skip(1).map((field) => MapEntry(field, error)),
          );
        }
        return null;
      },
    );
  }

  /// Custom form-level validation with a predicate function
  ///
  /// Example:
  /// ```dart
  /// final rule = FormRules.custom<String>(
  ///   predicate: (values) {
  ///     final start = values['startDate'] as DateTime?;
  ///     final end = values['endDate'] as DateTime?;
  ///     return start != null && end != null && start.isBefore(end);
  ///   },
  ///   error: 'End date must be after start date',
  ///   errorFields: ['endDate'],
  /// );
  /// ```
  static FormRule<E> custom<E>({
    required bool Function(Map<String, dynamic> values) predicate,
    required E error,
    List<String> errorFields = const [],
  }) {
    return FormRule<E>(
      validator: (values) {
        if (!predicate(values)) {
          if (errorFields.isEmpty) {
            // If no specific fields, return generic error
            return {'_form': error};
          }
          return Map.fromEntries(
            errorFields.map((field) => MapEntry(field, error)),
          );
        }
        return null;
      },
    );
  }

  /// Conditional validation - validate field only if condition is met
  ///
  /// Example:
  /// ```dart
  /// final rule = FormRules.when<String>(
  ///   condition: (values) => values['country'] == 'US',
  ///   field: 'zipCode',
  ///   validator: (value) => value?.toString().length == 5,
  ///   error: 'US ZIP code must be 5 digits',
  /// );
  /// ```
  static FormRule<E> when<E>({
    required bool Function(Map<String, dynamic> values) condition,
    required String field,
    required bool Function(dynamic value) validator,
    required E error,
  }) {
    return FormRule<E>(
      validator: (values) {
        if (condition(values)) {
          final value = values[field];
          if (!validator(value)) {
            return {field: error};
          }
        }
        return null;
      },
    );
  }
}
