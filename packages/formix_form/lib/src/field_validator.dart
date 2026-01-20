// import 'package:formix_core/formix_core.dart';

// import 'field_path.dart';

// /// Rule applied to a field with access to the full form.
// abstract class FormFieldRule<T, V, E> {
//   /// Validates [value] with access to [form].
//   ValidationResult<V, E> validate(T form, V value);
// }

// /// Marker for rules that can skip remaining validation.
// abstract class SkipRemainingRule<T, V, E> {
//   /// Returns `true` when remaining rules should be skipped.
//   bool shouldSkip(T form, V value);
// }

// /// Field validator abstraction used by form validators.
// abstract class FormField<T, E> {
//   /// Field path for error reporting.
//   FieldPath get path;

//   /// Validates the field and returns a list of errors.
//   List<E> validate(T form);
// }

// /// Adapter for [Formix] rules to be used as [FormFieldRule].
// class FormixFieldRule<T, V, E> implements FormFieldRule<T, V, E> {
//   const FormixFieldRule(this._validator);

//   final Formix<V, E> _validator;

//   @override
//   ValidationResult<V, E> validate(T form, V value) => _validator.validate(value);
// }

// /// Extension to lift [Formix] into [FormFieldRule].
// extension FormixFieldRuleExtension<T, V, E> on Formix<V, E> {
//   /// Wraps this validator as a form field rule.
//   FormFieldRule<T, V, E> asFieldRule() => FormixFieldRule<T, V, E>(this);
// }

// /// Field validator that selects a value and runs rules.
// class FieldValidator<T, V, E> implements FormField<T, E> {
//   /// Creates a field validator.
//   const FieldValidator({
//     required this.path,
//     required this.selector,
//     required this.validators,
//     this.when,
//     this.collectAll = true,
//   });

//   /// Creates a field validator from a string path.
//   factory FieldValidator.path(
//     String path, {
//     required V Function(T form) selector,
//     required List<FormFieldRule<T, V, E>> validators,
//     bool Function(T form)? when,
//     bool collectAll = true,
//   }) =>
//       FieldValidator(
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
//   final List<FormFieldRule<T, V, E>> validators;

//   /// Optional condition to enable validation.
//   final bool Function(T form)? when;

//   /// Whether to collect all errors for this field.
//   final bool collectAll;

//   /// Validates and returns a list of errors.
//   @override
//   List<E> validate(T form) {
//     if (when != null && !when!(form)) {
//       return const [];
//     }

//     final value = selector(form);
//     final errors = <E>[];

//     for (final rule in validators) {
//       if (rule is SkipRemainingRule<T, V, E> && rule.shouldSkip(form, value)) {
//         return errors;
//       }

//       final result = rule.validate(form, value);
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
