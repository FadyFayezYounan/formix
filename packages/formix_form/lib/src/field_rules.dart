// import 'package:formix_core/formix_core.dart';

// import 'field_validator.dart';

// /// Common cross-field rule helpers.
// abstract final class FieldRules {
//   /// Ensures the field equals [other].
//   static FormFieldRule<T, V, E> mustMatch<T, V, E>(
//     V Function(T form) other, {
//     required E error,
//   }) =>
//       _MustMatchRule(other: other, error: error);

//   /// Ensures the field does not equal [other].
//   static FormFieldRule<T, V, E> mustNotMatch<T, V, E>(
//     V Function(T form) other, {
//     required E error,
//   }) =>
//       _MustNotMatchRule(other: other, error: error);

//   /// Ensures the field is after [other].
//   static FormFieldRule<T, V extends Comparable<V>, E> mustBeAfter<T, V, E>(
//     V Function(T form) other, {
//     required E error,
//   }) =>
//       _MustBeAfterRule(other: other, error: error);

//   /// Ensures the field is before [other].
//   static FormFieldRule<T, V extends Comparable<V>, E> mustBeBefore<T, V, E>(
//     V Function(T form) other, {
//     required E error,
//   }) =>
//       _MustBeBeforeRule(other: other, error: error);

//   /// Requires a value when [condition] is true.
//   static FormFieldRule<T, V, E> requiredWhen<T, V, E>({
//     required bool Function(T form) condition,
//     required E error,
//     bool Function(V value)? isEmpty,
//   }) =>
//       _RequiredWhenRule(condition: condition, error: error, isEmpty: isEmpty);

//   /// Allows empty values when [condition] is true.
//   static FormFieldRule<T, V, E> optionalWhen<T, V, E>({
//     required bool Function(T form) condition,
//     bool Function(V value)? isEmpty,
//   }) =>
//       _OptionalWhenRule(condition: condition, isEmpty: isEmpty);
// }

// class _MustMatchRule<T, V, E> implements FormFieldRule<T, V, E> {
//   _MustMatchRule({required this.other, required this.error});

//   final V Function(T form) other;
//   final E error;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     return value == other(form) ? Valid(value) : Invalid(error);
//   }
// }

// class _MustNotMatchRule<T, V, E> implements FormFieldRule<T, V, E> {
//   _MustNotMatchRule({required this.other, required this.error});

//   final V Function(T form) other;
//   final E error;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     return value != other(form) ? Valid(value) : Invalid(error);
//   }
// }

// class _MustBeAfterRule<T, V extends Comparable<V>, E>
//     implements FormFieldRule<T, V, E> {
//   _MustBeAfterRule({required this.other, required this.error});

//   final V Function(T form) other;
//   final E error;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     return value.compareTo(other(form)) > 0 ? Valid(value) : Invalid(error);
//   }
// }

// class _MustBeBeforeRule<T, V extends Comparable<V>, E>
//     implements FormFieldRule<T, V, E> {
//   _MustBeBeforeRule({required this.other, required this.error});

//   final V Function(T form) other;
//   final E error;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     return value.compareTo(other(form)) < 0 ? Valid(value) : Invalid(error);
//   }
// }

// class _RequiredWhenRule<T, V, E> implements FormFieldRule<T, V, E> {
//   _RequiredWhenRule({
//     required this.condition,
//     required this.error,
//     bool Function(V value)? isEmpty,
//   }) : _isEmpty = isEmpty ?? _defaultIsEmpty;

//   final bool Function(T form) condition;
//   final E error;
//   final bool Function(V value) _isEmpty;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     if (!condition(form)) return Valid(value);
//     return _isEmpty(value) ? Invalid(error) : Valid(value);
//   }
// }

// class _OptionalWhenRule<T, V, E>
//     implements FormFieldRule<T, V, E>, SkipRemainingRule<T, V, E> {
//   _OptionalWhenRule({
//     required this.condition,
//     bool Function(V value)? isEmpty,
//   }) : _isEmpty = isEmpty ?? _defaultIsEmpty;

//   final bool Function(T form) condition;
//   final bool Function(V value) _isEmpty;

//   @override
//   ValidationResult<V, E> validate(T form, V value) {
//     return Valid(value);
//   }

//   @override
//   bool shouldSkip(T form, V value) => condition(form) && _isEmpty(value);
// }

// bool _defaultIsEmpty<T>(T value) {
//   if (value is String) return value.isEmpty;
//   if (value is Iterable) return value.isEmpty;
//   if (value is Map) return value.isEmpty;
//   return false;
// }
