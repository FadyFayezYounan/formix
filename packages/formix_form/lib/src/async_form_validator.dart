// import 'package:formix_async/formix_async.dart';

// import 'async_field_validator.dart';
// import 'field_path.dart';
// import 'form_validation_result.dart';

// /// Validates a form model using async field validators.
// class AsyncFormValidator<T, E> {
//   /// Creates an async form validator.
//   const AsyncFormValidator({required this.fields});

//   /// Field validators to apply.
//   final List<AsyncFormField<T, E>> fields;

//   /// Validates the form and returns a [FormValidationResult].
//   Future<FormValidationResult<T, E>> validateAsync(
//     T form, {
//     CancellationToken? token,
//     Duration? timeout,
//   }) async {
//     final errors = <FieldPath, List<E>>{};

//     for (final field in fields) {
//       final fieldErrors = await field.validateAsync(
//         form,
//         token: token,
//         timeout: timeout,
//       );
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
