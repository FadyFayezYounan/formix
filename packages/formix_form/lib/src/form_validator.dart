// import 'field_path.dart';
// import 'field_validator.dart';
// import 'form_validation_result.dart';

// /// Validates a form model using field validators.
// class FormValidator<T, E> {
//   /// Creates a form validator.
//   const FormValidator({required this.fields});

//   /// Field validators to apply.
//   final List<FormField<T, E>> fields;

//   /// Validates the form and returns a [FormValidationResult].
//   FormValidationResult<T, E> validate(T form) {
//     final errors = <FieldPath, List<E>>{};

//     for (final field in fields) {
//       final fieldErrors = field.validate(form);
//       if (fieldErrors.isNotEmpty) {
//         final existing = errors[field.path];
//         if (existing == null) {
//           errors[field.path] = fieldErrors;
//         } else {
//           existing.addAll(fieldErrors);
//         }
//       }
//     }

//     return FormValidationResult(value: form, errors: errors);
//   }
// }
