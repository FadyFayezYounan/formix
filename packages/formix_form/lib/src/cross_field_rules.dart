/// Base class for cross-field validation rules.
///
/// Cross-field rules validate relationships between multiple fields.
abstract class CrossFieldRule<TForm, E> {
  /// Validates the form and returns errors mapped by field path.
  ///
  /// Returns an empty map if validation passes.
  Map<String, List<E>> validate(TForm form);

  /// Creates a rule that validates two fields have equal values.
  ///
  /// ```dart
  /// CrossFieldRule.mustMatch(
  ///   field1Path: 'password',
  ///   field2Path: 'confirmPassword',
  ///   getField1: (form) => form.password,
  ///   getField2: (form) => form.confirmPassword,
  ///   error: 'Passwords must match',
  /// )
  /// ```
  static CrossFieldRule<TForm, E> mustMatch<TForm, T, E>({
    required String field1Path,
    required String field2Path,
    required T Function(TForm) getField1,
    required T Function(TForm) getField2,
    required E error,
    String? errorFieldPath,
  }) =>
      _MustMatchRule(
        field1Path: field1Path,
        field2Path: field2Path,
        getField1: getField1,
        getField2: getField2,
        error: error,
        errorFieldPath: errorFieldPath ?? field2Path,
      );

  /// Creates a rule that validates two fields have different values.
  ///
  /// ```dart
  /// CrossFieldRule.mustNotMatch(
  ///   field1Path: 'currentPassword',
  ///   field2Path: 'newPassword',
  ///   getField1: (form) => form.currentPassword,
  ///   getField2: (form) => form.newPassword,
  ///   error: 'New password must be different',
  /// )
  /// ```
  static CrossFieldRule<TForm, E> mustNotMatch<TForm, T, E>({
    required String field1Path,
    required String field2Path,
    required T Function(TForm) getField1,
    required T Function(TForm) getField2,
    required E error,
    String? errorFieldPath,
  }) =>
      _MustNotMatchRule(
        field1Path: field1Path,
        field2Path: field2Path,
        getField1: getField1,
        getField2: getField2,
        error: error,
        errorFieldPath: errorFieldPath ?? field2Path,
      );

  /// Creates a rule that validates a date field is after another.
  ///
  /// ```dart
  /// CrossFieldRule.mustBeAfter(
  ///   datePath: 'endDate',
  ///   afterPath: 'startDate',
  ///   getDate: (form) => form.endDate,
  ///   getAfter: (form) => form.startDate,
  ///   error: 'End date must be after start date',
  /// )
  /// ```
  static CrossFieldRule<TForm, E> mustBeAfter<TForm, E>({
    required String datePath,
    required String afterPath,
    required DateTime Function(TForm) getDate,
    required DateTime Function(TForm) getAfter,
    required E error,
  }) =>
      _MustBeAfterRule(
        datePath: datePath,
        afterPath: afterPath,
        getDate: getDate,
        getAfter: getAfter,
        error: error,
      );

  /// Creates a rule that validates a date field is before another.
  ///
  /// ```dart
  /// CrossFieldRule.mustBeBefore(
  ///   datePath: 'startDate',
  ///   beforePath: 'endDate',
  ///   getDate: (form) => form.startDate,
  ///   getBefore: (form) => form.endDate,
  ///   error: 'Start date must be before end date',
  /// )
  /// ```
  static CrossFieldRule<TForm, E> mustBeBefore<TForm, E>({
    required String datePath,
    required String beforePath,
    required DateTime Function(TForm) getDate,
    required DateTime Function(TForm) getBefore,
    required E error,
  }) =>
      _MustBeBeforeRule(
        datePath: datePath,
        beforePath: beforePath,
        getDate: getDate,
        getBefore: getBefore,
        error: error,
      );

  /// Creates a rule that makes a field required based on a condition.
  ///
  /// ```dart
  /// CrossFieldRule.requiredWhen(
  ///   fieldPath: 'companyName',
  ///   getValue: (form) => form.companyName,
  ///   condition: (form) => form.isBusinessAccount,
  ///   error: 'Company name is required for business accounts',
  /// )
  /// ```
  static CrossFieldRule<TForm, E> requiredWhen<TForm, T, E>({
    required String fieldPath,
    required T Function(TForm) getValue,
    required bool Function(TForm) condition,
    required E error,
    bool Function(T)? isEmpty,
  }) =>
      _RequiredWhenRule(
        fieldPath: fieldPath,
        getValue: getValue,
        condition: condition,
        error: error,
        isEmpty: isEmpty,
      );

  /// Creates a custom cross-field validation rule.
  ///
  /// ```dart
  /// CrossFieldRule.custom(
  ///   validate: (form) {
  ///     if (form.total != form.items.fold(0, (sum, item) => sum + item.price)) {
  ///       return {'total': ['Total does not match items']};
  ///     }
  ///     return {};
  ///   },
  /// )
  /// ```
  static CrossFieldRule<TForm, E> custom<TForm, E>({
    required Map<String, List<E>> Function(TForm) validateFn,
  }) =>
      _CustomCrossFieldRule(validateFn);
}

class _MustMatchRule<TForm, T, E> extends CrossFieldRule<TForm, E> {
  final String field1Path;
  final String field2Path;
  final T Function(TForm) getField1;
  final T Function(TForm) getField2;
  final E error;
  final String errorFieldPath;

  _MustMatchRule({
    required this.field1Path,
    required this.field2Path,
    required this.getField1,
    required this.getField2,
    required this.error,
    required this.errorFieldPath,
  });

  @override
  Map<String, List<E>> validate(TForm form) {
    final value1 = getField1(form);
    final value2 = getField2(form);

    if (value1 != value2) {
      return {
        errorFieldPath: [error]
      };
    }
    return {};
  }
}

class _MustNotMatchRule<TForm, T, E> extends CrossFieldRule<TForm, E> {
  final String field1Path;
  final String field2Path;
  final T Function(TForm) getField1;
  final T Function(TForm) getField2;
  final E error;
  final String errorFieldPath;

  _MustNotMatchRule({
    required this.field1Path,
    required this.field2Path,
    required this.getField1,
    required this.getField2,
    required this.error,
    required this.errorFieldPath,
  });

  @override
  Map<String, List<E>> validate(TForm form) {
    final value1 = getField1(form);
    final value2 = getField2(form);

    if (value1 == value2) {
      return {
        errorFieldPath: [error]
      };
    }
    return {};
  }
}

class _MustBeAfterRule<TForm, E> extends CrossFieldRule<TForm, E> {
  final String datePath;
  final String afterPath;
  final DateTime Function(TForm) getDate;
  final DateTime Function(TForm) getAfter;
  final E error;

  _MustBeAfterRule({
    required this.datePath,
    required this.afterPath,
    required this.getDate,
    required this.getAfter,
    required this.error,
  });

  @override
  Map<String, List<E>> validate(TForm form) {
    final date = getDate(form);
    final after = getAfter(form);

    if (!date.isAfter(after)) {
      return {
        datePath: [error]
      };
    }
    return {};
  }
}

class _MustBeBeforeRule<TForm, E> extends CrossFieldRule<TForm, E> {
  final String datePath;
  final String beforePath;
  final DateTime Function(TForm) getDate;
  final DateTime Function(TForm) getBefore;
  final E error;

  _MustBeBeforeRule({
    required this.datePath,
    required this.beforePath,
    required this.getDate,
    required this.getBefore,
    required this.error,
  });

  @override
  Map<String, List<E>> validate(TForm form) {
    final date = getDate(form);
    final before = getBefore(form);

    if (!date.isBefore(before)) {
      return {
        datePath: [error]
      };
    }
    return {};
  }
}

class _RequiredWhenRule<TForm, T, E> extends CrossFieldRule<TForm, E> {
  final String fieldPath;
  final T Function(TForm) getValue;
  final bool Function(TForm) condition;
  final E error;
  final bool Function(T)? isEmpty;

  _RequiredWhenRule({
    required this.fieldPath,
    required this.getValue,
    required this.condition,
    required this.error,
    this.isEmpty,
  });

  @override
  Map<String, List<E>> validate(TForm form) {
    if (!condition(form)) {
      return {};
    }

    final value = getValue(form);
    if (_isValueEmpty(value)) {
      return {
        fieldPath: [error]
      };
    }
    return {};
  }

  bool _isValueEmpty(T value) {
    if (isEmpty != null) {
      return isEmpty!(value);
    }

    // Default empty checks
    if (value == null) return true;
    if (value is String) return value.isEmpty;
    if (value is Iterable) return value.isEmpty;
    if (value is Map) return value.isEmpty;
    return false;
  }
}

class _CustomCrossFieldRule<TForm, E> extends CrossFieldRule<TForm, E> {
  final Map<String, List<E>> Function(TForm) validateFn;

  _CustomCrossFieldRule(this.validateFn);

  @override
  Map<String, List<E>> validate(TForm form) => validateFn(form);
}
