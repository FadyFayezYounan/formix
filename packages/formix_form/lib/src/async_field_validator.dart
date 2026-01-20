// import 'package:formix_async/formix_async.dart';
// import 'package:formix_core/formix_core.dart';

// import 'field_path.dart';
// import 'field_validator.dart';

// /// Async rule applied to a field with access to the full form.
// abstract class AsyncFormFieldRule<T, V, E> {
//   /// Validates [value] with access to [form].
//   Future<ValidationResult<V, E>> validateAsync(
//     T form,
//     V value, {
//     CancellationToken? token,
//     Duration? timeout,
//   });
// }

// /// Marker for async rules that can skip remaining validation.
// abstract class AsyncSkipRemainingRule<T, V, E> {
//   /// Returns `true` when remaining rules should be skipped.
//   bool shouldSkip(T form, V value);
// }

// /// Async field validator abstraction used by async form validators.
// abstract class AsyncFormField<T, E> {
//   /// Field path for error reporting.
//   FieldPath get path;

//   /// Validates the field and returns a list of errors.
//   Future<List<E>> validateAsync(
//     T form, {
//     CancellationToken? token,
//     Duration? timeout,
//   });
// }

// /// Adapter for [AsyncFormix] rules to be used as [AsyncFormFieldRule].
// class AsyncFormixFieldRule<T, V, E> implements AsyncFormFieldRule<T, V, E> {
//   const AsyncFormixFieldRule(this._validator);

//   final AsyncFormix<V, E> _validator;

//   @override
//   Future<ValidationResult<V, E>> validateAsync(
//     T form,
//     V value, {
//     CancellationToken? token,
//     Duration? timeout,
//   }) =>
//       _validator.validateAsync(value, token: token, timeout: timeout);
// }

// /// Adapter for sync [FormFieldRule] to be used in async validation.
// class SyncFieldRuleAdapter<T, V, E>
//     implements AsyncFormFieldRule<T, V, E>, AsyncSkipRemainingRule<T, V, E> {
//   const SyncFieldRuleAdapter(this._rule);

//   final FormFieldRule<T, V, E> _rule;

//   @override
//   bool shouldSkip(T form, V value) {
//     if (_rule is SkipRemainingRule<T, V, E>) {
//       return (_rule as SkipRemainingRule<T, V, E>).shouldSkip(form, value);
//     }
//     return false;
//   }

//   @override
//   Future<ValidationResult<V, E>> validateAsync(
//     T form,
//     V value, {
//     CancellationToken? token,
//     Duration? timeout,
//   }) async {
//     token?.throwIfCancelled();
//     return _rule.validate(form, value);
//   }
// }

// /// Extension to lift [AsyncFormix] into async field rules.
// extension AsyncFormixFieldRuleExtension<T, V, E> on AsyncFormix<V, E> {
//   /// Wraps this validator as an async form field rule.
//   AsyncFormFieldRule<T, V, E> asAsyncFieldRule() =>
//       AsyncFormixFieldRule<T, V, E>(this);
// }

// /// Field validator that selects a value and runs async rules.
// class AsyncFieldValidator<T, V, E> implements AsyncFormField<T, E> {
//   /// Creates a field validator.
//   const AsyncFieldValidator({
//     required this.path,
//     required this.selector,
//     required this.validators,
//     this.when,
//     this.collectAll = true,
//   });

//   /// Creates a field validator from a string path.
//   factory AsyncFieldValidator.path(
//     String path, {
//     required V Function(T form) selector,
//     required List<AsyncFormFieldRule<T, V, E>> validators,
//     bool Function(T form)? when,
//     bool collectAll = true,
//   }) =>
//       AsyncFieldValidator(
//         path: FieldPath.parse(path),
//         selector: selector,
//         validators: validators,
//         when: when,
//         collectAll: collectAll,
//       );

//   /// Path for this field.
//   @override
//   final FieldPath path;

//   /// Selects the field value from the form.
//   final V Function(T form) selector;

//   /// Rules to apply.
//   final List<AsyncFormFieldRule<T, V, E>> validators;

//   /// Optional condition to enable validation.
//   final bool Function(T form)? when;

//   /// Whether to collect all errors for this field.
//   final bool collectAll;

//   /// Validates and returns a list of errors.
//   @override
//   Future<List<E>> validateAsync(
//     T form, {
//     CancellationToken? token,
//     Duration? timeout,
//   }) async {
//     if (when != null && !when!(form)) {
//       return const [];
//     }

//     final value = selector(form);
//     final errors = <E>[];

//     for (final rule in validators) {
//       if (rule is AsyncSkipRemainingRule<T, V, E> &&
//           rule.shouldSkip(form, value)) {
//         return errors;
//       }

//       final result = await rule.validateAsync(
//         form,
//         value,
//         token: token,
//         timeout: timeout,
//       );

//       switch (result) {
//         case Valid():
//           break;
//         case Invalid(:final error):
//           errors.add(error);
//           if (!collectAll) return errors;
//         case InvalidAll(errors: final allErrors):
//           errors.addAll(allErrors);
//           if (!collectAll) return errors;
//       }
//     }

//     return errors;
//   }
// }
