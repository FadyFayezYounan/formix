import 'package:formix_core/formix_core.dart';
import 'null_policy.dart';

/// Extension to convert [Formix] validators to Flutter field validators.
extension FormixFlutterExtension<E> on Formix<String, E> {
  /// Converts this validator to a `String? Function(String?)` for
  /// use with `TextFormField.validator`.
  ///
  /// ## With String Errors (Default)
  ///
  /// When [E] is `String`, no formatter is needed:
  ///
  /// ```dart
  /// final validator = Formix.all<String, String>([
  ///   StringRules.required(error: 'Required'),
  /// ]);
  ///
  /// TextFormField(
  ///   validator: validator.toFieldValidator(),
  /// )
  /// ```
  ///
  /// ## With Custom Error Types
  ///
  /// When [E] is not `String`, provide a formatter:
  ///
  /// ```dart
  /// final validator = Formix.all<String, EmailError>([
  ///   StringRules.required(error: EmailError.empty),
  /// ]);
  ///
  /// TextFormField(
  ///   validator: validator.toFieldValidator(
  ///     formatter: (error) => switch (error) {
  ///       EmailError.empty => 'Email is required',
  ///       EmailError.invalid => 'Invalid email',
  ///     },
  ///   ),
  /// )
  /// ```
  ///
  /// ## Null Policy
  ///
  /// Configure how null values are handled:
  ///
  /// ```dart
  /// validator.toFieldValidator(
  ///   nullPolicy: NullPolicy.treatAsEmpty, // default
  /// )
  /// ```
  String? Function(String?) toFieldValidator({
    String Function(E error)? formatter,
    NullPolicy<E>? nullPolicy,
  }) {
    final policy = nullPolicy ?? NullPolicy<E>.treatAsEmpty();

    return (String? input) {
      // Handle null input according to policy
      final String value;
      switch (policy) {
        case TreatAsEmpty<E>():
          value = input ?? '';
        case TreatAsInvalid<E>(:final error):
          if (input == null) {
            return _formatError(error, formatter);
          }
          value = input;
        case TransformNull<E>(:final transform):
          value = input ?? transform();
      }

      // Run validation
      final result = validate(value);

      // Return formatted error or null (valid)
      return switch (result) {
        Valid() => null,
        Invalid(:final error) => _formatError(error, formatter),
        InvalidAll(:final errors) =>
          errors.isNotEmpty ? _formatError(errors.first, formatter) : null,
      };
    };
  }

  String _formatError(E error, String Function(E)? formatter) {
    if (formatter != null) {
      return formatter(error);
    }
    if (error is String) {
      return error;
    }
    // Fallback for non-String errors without formatter
    return error.toString();
  }
}

/// Extension to convert [Formix] validators of any type to a validator function.
extension FormixValidatorExtension<T, E> on Formix<T, E> {
  /// Converts this validator to a function that returns formatted error or null.
  ///
  /// Use this for non-String value types (like int, custom models).
  ///
  /// ```dart
  /// final ageValidator = Formix.all<int, String>([
  ///   NumberRules.range(0, 150, error: 'Invalid age'),
  /// ]);
  ///
  /// // In your form
  /// final age = int.tryParse(ageController.text);
  /// if (age != null) {
  ///   final error = ageValidator.toValidator()(age);
  ///   if (error != null) {
  ///     // Show error
  ///   }
  /// }
  /// ```
  String? Function(T value) toValidator([String Function(E error)? formatter]) {
    return (T value) {
      final result = validate(value);
      return switch (result) {
        Valid() => null,
        Invalid(:final error) => _formatError(error, formatter),
        InvalidAll(:final errors) =>
          errors.isNotEmpty ? _formatError(errors.first, formatter) : null,
      };
    };
  }

  String _formatError(E error, String Function(E)? formatter) {
    if (formatter != null) {
      return formatter(error);
    }
    if (error is String) {
      return error;
    }
    return error.toString();
  }
}
