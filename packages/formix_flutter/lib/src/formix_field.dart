import 'package:flutter/material.dart';
import 'package:formix_core/formix_core.dart';
import 'field_controller.dart';
import 'form_controller.dart';
import 'formix_form.dart';

/// A builder function that creates a widget based on field state
typedef FormixFieldBuilder<T, E> = Widget Function(
  BuildContext context,
  FieldController<T, E> controller,
);

/// A widget that connects a form field to a [FieldController]
///
/// This widget automatically registers the field with its parent [FormixForm]
/// and rebuilds when the field state changes.
///
/// Example:
/// ```dart
/// FormixField<String, String>(
///   name: 'email',
///   validator: StringRules.email('Invalid email'),
///   builder: (context, controller) {
///     return TextFormField(
///       onChanged: controller.updateValue,
///       onTap: controller.markTouched,
///       decoration: InputDecoration(
///         labelText: 'Email',
///         errorText: controller.touched ? controller.firstError : null,
///       ),
///     );
///   },
/// )
/// ```
class FormixField<T, E> extends StatefulWidget {
  /// The unique name/identifier for this field
  final String name;

  /// The validator for this field
  final Formix<T, E> validator;

  /// Builder function that creates the widget
  final FormixFieldBuilder<T, E> builder;

  /// Initial value for the field
  final T? initialValue;

  /// Whether to automatically validate on value change
  final bool autovalidate;

  const FormixField({
    super.key,
    required this.name,
    required this.validator,
    required this.builder,
    this.initialValue,
    this.autovalidate = false,
  });

  @override
  State<FormixField<T, E>> createState() => _FormixFieldState<T, E>();
}

class _FormixFieldState<T, E> extends State<FormixField<T, E>> {
  late FieldController<T, E> _controller;
  FormixController<E>? _formController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Get or create the form controller
    _formController = FormixForm.maybeOf<E>(context);

    // Register the field with the form controller or create a standalone controller
    if (_formController != null) {
      _controller = _formController!.registerField<T>(
        name: widget.name,
        validator: widget.validator,
        initialValue: widget.initialValue,
      );
    } else {
      // Standalone field controller (not in a form)
      _controller = FieldController<T, E>(
        name: widget.name,
        validator: widget.validator,
        initialValue: widget.initialValue,
      );
    }

    _controller.addListener(_onFieldChanged);
  }

  @override
  void didUpdateWidget(FormixField<T, E> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If the validator changed, update it
    if (oldWidget.validator != widget.validator) {
      // Unregister old field
      _formController?.unregisterField(oldWidget.name);

      // Register new field
      if (_formController != null) {
        _controller = _formController!.registerField<T>(
          name: widget.name,
          validator: widget.validator,
          initialValue: widget.initialValue,
        );
      } else {
        _controller = FieldController<T, E>(
          name: widget.name,
          validator: widget.validator,
          initialValue: widget.initialValue,
        );
      }

      _controller.addListener(_onFieldChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onFieldChanged);
    // If not managed by a form, dispose the controller
    if (_formController == null) {
      _controller.dispose();
    } else {
      _formController!.unregisterField(widget.name);
    }
    super.dispose();
  }

  void _onFieldChanged() {
    if (widget.autovalidate || _controller.validated) {
      _controller.validate();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controller);
  }
}

/// Pre-built FormixTextField widget for common text input use case
class FormixTextField<E> extends StatelessWidget {
  /// The unique name/identifier for this field
  final String name;

  /// The validator for this field
  final Formix<String, E> validator;

  /// Input decoration
  final InputDecoration? decoration;

  /// Initial value
  final String? initialValue;

  /// Text editing controller (optional)
  final TextEditingController? controller;

  /// Keyboard type
  final TextInputType? keyboardType;

  /// Text input action
  final TextInputAction? textInputAction;

  /// Obscure text (for passwords)
  final bool obscureText;

  /// Max length
  final int? maxLength;

  /// Max lines
  final int? maxLines;

  /// Error formatter
  final String Function(E error)? errorFormatter;

  /// Whether to show errors only after field is touched
  final bool showErrorOnlyWhenTouched;

  /// On field submitted callback
  final ValueChanged<String>? onFieldSubmitted;

  const FormixTextField({
    super.key,
    required this.name,
    required this.validator,
    this.decoration,
    this.initialValue,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLength,
    this.maxLines = 1,
    this.errorFormatter,
    this.showErrorOnlyWhenTouched = true,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return FormixField<String, E>(
      name: name,
      validator: validator,
      initialValue: initialValue,
      builder: (context, fieldController) {
        final textController =
            controller ?? TextEditingController(text: fieldController.value);

        // Sync field controller value with text controller
        if (controller == null) {
          textController.addListener(() {
            if (textController.text != fieldController.value) {
              fieldController.updateValue(textController.text);
            }
          });
        }

        String? errorText;
        if (fieldController.hasErrors) {
          if (!showErrorOnlyWhenTouched || fieldController.touched) {
            final error = fieldController.firstError;
            if (error != null) {
              errorText = errorFormatter?.call(error) ?? error.toString();
            }
          }
        }

        return TextField(
          controller: textController,
          decoration: (decoration ?? const InputDecoration()).copyWith(
            errorText: errorText,
          ),
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          maxLength: maxLength,
          maxLines: maxLines,
          onChanged: (value) {
            fieldController.updateValue(value);
          },
          onTap: () {
            fieldController.markTouched();
          },
          onSubmitted: onFieldSubmitted,
        );
      },
    );
  }
}
