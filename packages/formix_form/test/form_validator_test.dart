// import 'package:formix_form/formix_form.dart';
// import 'package:formix_string/formix_string.dart';
// import 'package:test/test.dart';

// class RegistrationForm {
//   RegistrationForm({required this.password, required this.confirmPassword});

//   final String password;
//   final String confirmPassword;
// }

// void main() {
//   test('FormValidator aggregates field errors', () {
//     final validator = FormValidator<RegistrationForm, String>(
//       fields: [
//         FieldValidator.path(
//           'password',
//           selector: (form) => form.password,
//           validators: [StringRules.required(error: 'Required').asFieldRule()],
//         ),
//         FieldValidator.path(
//           'confirmPassword',
//           selector: (form) => form.confirmPassword,
//           validators: [
//             StringRules.required(error: 'Required').asFieldRule(),
//             FieldRules.mustMatch<RegistrationForm, String, String>(
//               (form) => form.password,
//               error: 'Passwords must match',
//             ),
//           ],
//         ),
//       ],
//     );

//     final result = validator.validate(
//       RegistrationForm(password: 'secret', confirmPassword: ''),
//     );

//     expect(result.isInvalid, isTrue);
//     expect(result.errorsByPath['confirmPassword'], ['Required']);
//   });

//   test('FieldValidator condition skips validation', () {
//     final validator = FormValidator<RegistrationForm, String>(
//       fields: [
//         FieldValidator.path(
//           'confirmPassword',
//           selector: (form) => form.confirmPassword,
//           when: (form) => form.password.isNotEmpty,
//           validators: [
//             StringRules.required(error: 'Required').asFieldRule(),
//           ],
//         ),
//       ],
//     );

//     final result = validator.validate(
//       RegistrationForm(password: '', confirmPassword: ''),
//     );

//     expect(result.isValid, isTrue);
//   });
// }
