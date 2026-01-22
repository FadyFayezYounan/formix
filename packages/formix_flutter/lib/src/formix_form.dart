import 'package:flutter/material.dart';
import 'form_controller.dart';

/// Autovalidation mode for form fields
enum FormixAutovalidateMode {
  /// Never automatically validate
  disabled,

  /// Validate after the first user interaction
  onUserInteraction,

  /// Always validate on every change
  always,
}

/// A form widget that manages validation state for multiple fields
///
/// This widget provides a [FormixController] to its descendants and handles
/// form-level validation, submission, and state management.
///
/// Example:
/// ```dart
/// final controller = FormixController<String>();
///
/// FormixForm<String>(
///   controller: controller,
///   onSubmit: () {
///     if (controller.validateAll().isValid) {
///       // Handle form submission
///       print('Form values: ${controller.values}');
///     }
///   },
///   child: Column(
///     children: [
///       FormixTextField(
///         name: 'email',
///         validator: StringRules.email('Invalid email'),
///         decoration: InputDecoration(labelText: 'Email'),
///       ),
///       ElevatedButton(
///         onPressed: () => FormixForm.of<String>(context).submit(),
///         child: Text('Submit'),
///       ),
///     ],
///   ),
/// )
/// ```
class FormixForm<E> extends StatefulWidget {
  /// The controller that manages form state
  final FormixController<E> controller;

  /// The child widget tree
  final Widget child;

  /// Callback when the form is submitted
  final VoidCallback? onSubmit;

  /// When to automatically validate fields
  final FormixAutovalidateMode autovalidateMode;

  /// Callback when any field changes
  final VoidCallback? onChanged;

  const FormixForm({
    super.key,
    required this.controller,
    required this.child,
    this.onSubmit,
    this.autovalidateMode = FormixAutovalidateMode.disabled,
    this.onChanged,
  });

  /// Get the nearest [FormixController] from the widget tree
  static FormixController<E> of<E>(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FormixScope<E>>();
    if (scope == null) {
      throw FlutterError(
        'FormixForm.of() called with a context that does not contain a FormixForm.\n'
        'No FormixForm ancestor could be found starting from the context that was passed to FormixForm.of().',
      );
    }
    return scope.controller;
  }

  /// Try to get the nearest [FormixController] from the widget tree
  /// Returns null if not found
  static FormixController<E>? maybeOf<E>(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FormixScope<E>>();
    return scope?.controller;
  }

  @override
  State<FormixForm<E>> createState() => _FormixFormState<E>();
}

class _FormixFormState<E> extends State<FormixForm<E>> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(FormixForm<E> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    widget.onChanged?.call();

    // Auto-validate if needed
    if (widget.autovalidateMode == FormixAutovalidateMode.always) {
      widget.controller.validateAll();
    } else if (widget.autovalidateMode ==
            FormixAutovalidateMode.onUserInteraction &&
        widget.controller.touched) {
      widget.controller.validateAll();
    }
  }

  void _handleSubmit() {
    // Mark all fields as touched on submit
    widget.controller.markAllTouched();

    // Validate the form
    final result = widget.controller.validateAll();

    // Call onSubmit only if valid
    if (result.isValid) {
      widget.onSubmit?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _FormixScope<E>(
      controller: widget.controller,
      onSubmit: _handleSubmit,
      autovalidateMode: widget.autovalidateMode,
      child: widget.child,
    );
  }
}

/// InheritedWidget that provides form state to descendants
class _FormixScope<E> extends InheritedWidget {
  final FormixController<E> controller;
  final VoidCallback onSubmit;
  final FormixAutovalidateMode autovalidateMode;

  const _FormixScope({
    required this.controller,
    required this.onSubmit,
    required this.autovalidateMode,
    required super.child,
  });

  @override
  bool updateShouldNotify(_FormixScope<E> oldWidget) {
    return controller != oldWidget.controller ||
        autovalidateMode != oldWidget.autovalidateMode;
  }
}

/// Extension to add submit method to FormixController in the context of a form
extension FormixFormExtension<E> on FormixController<E> {
  /// Submit the form (validates and calls onSubmit if valid)
  void submit(BuildContext context) {
    final scope = context.findAncestorWidgetOfExactType<_FormixScope<E>>();
    scope?.onSubmit();
  }
}
