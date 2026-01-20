import 'package:flutter/material.dart';
import 'package:formix_flutter/formix_flutter.dart';
import 'package:formix_string/formix_string.dart';
import 'package:formix_number/formix_number.dart';

void main() {
  runApp(const FormixExampleApp());
}

class FormixExampleApp extends StatelessWidget {
  const FormixExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formix Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
        ),
      ),
      home: const RegistrationPage(),
    );
  }
}

// ============================================================================
// Error Types (i18n-ready pattern)
// ============================================================================

/// Sealed class for form errors - demonstrates rich error types.
sealed class FormError {
  const FormError();
}

// Email errors
class EmailRequired extends FormError {
  const EmailRequired();
}

class EmailInvalid extends FormError {
  const EmailInvalid();
}

class EmailTooLong extends FormError {
  final int maxLength;
  const EmailTooLong(this.maxLength);
}

// Password errors
class PasswordRequired extends FormError {
  const PasswordRequired();
}

class PasswordTooShort extends FormError {
  final int minLength;
  const PasswordTooShort(this.minLength);
}

class PasswordMissingUppercase extends FormError {
  const PasswordMissingUppercase();
}

class PasswordMissingDigit extends FormError {
  const PasswordMissingDigit();
}

// Age errors
class AgeRequired extends FormError {
  const AgeRequired();
}

class AgeInvalidFormat extends FormError {
  const AgeInvalidFormat();
}

class AgeOutOfRange extends FormError {
  final int min;
  final int max;
  const AgeOutOfRange(this.min, this.max);
}

// ============================================================================
// Error Formatter (i18n-ready)
// ============================================================================

/// Formats errors to user-friendly strings.
/// In a real app, this would use localization.
String formatFormError(FormError error) => switch (error) {
  EmailRequired() => 'Email is required',
  EmailInvalid() => 'Please enter a valid email address',
  EmailTooLong(:final maxLength) =>
    'Email must be at most $maxLength characters',
  PasswordRequired() => 'Password is required',
  PasswordTooShort(:final minLength) =>
    'Password must be at least $minLength characters',
  PasswordMissingUppercase() =>
    'Password must contain at least one uppercase letter',
  PasswordMissingDigit() => 'Password must contain at least one digit',
  AgeRequired() => 'Age is required',
  AgeInvalidFormat() => 'Please enter a valid number',
  AgeOutOfRange(:final min, :final max) => 'Age must be between $min and $max',
};

// ============================================================================
// Registration Page
// ============================================================================

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();

  bool _obscurePassword = true;

  // ============================================================================
  // Validators using sealed class errors
  // ============================================================================

  final _emailValidator = Validate.all<String, FormError>([
    StringRules.required(error: const EmailRequired()),
    StringRules.email(error: const EmailInvalid()),
    StringRules.maxLength(100, error: const EmailTooLong(100)),
  ]);

  final _passwordValidator = Validate.all<String, FormError>([
    StringRules.required(error: const PasswordRequired()),
    StringRules.minLength(8, error: const PasswordTooShort(8)),
    StringRules.hasUppercase(error: const PasswordMissingUppercase()),
    StringRules.hasDigit(error: const PasswordMissingDigit()),
  ]);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Form is valid! 🎉'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  /// Validates age - demonstrates parsing flow with number rules.
  String? _validateAge(String? value) {
    // First validate as string
    if (value == null || value.isEmpty) {
      return formatFormError(const AgeRequired());
    }

    // Try to parse
    final age = int.tryParse(value);
    if (age == null) {
      return formatFormError(const AgeInvalidFormat());
    }

    // Validate as number
    final ageValidator = Validate.all<int, FormError>([
      NumberRules.range(13, 120, error: const AgeOutOfRange(13, 120)),
    ]);

    return ageValidator.toValidator(formatFormError)(age);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formix Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Text(
                'Create Account',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Demonstrating Formix validation with sealed class errors',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),

              // Email field
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _emailValidator.toFieldValidator(
                  formatter: formatFormError,
                ),
              ),
              const SizedBox(height: 16),

              // Password field
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'At least 8 characters',
                  prefixIcon: const Icon(Icons.lock_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                validator: _passwordValidator.toFieldValidator(
                  formatter: formatFormError,
                ),
              ),
              const SizedBox(height: 16),

              // Age field
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  hintText: '18',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: _validateAge,
              ),
              const SizedBox(height: 32),

              // Submit button
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Create Account',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 24),

              // Info card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Validation Features',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '• Email: required, valid format, max 100 chars',
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '• Password: required, min 8 chars, uppercase, digit',
                      ),
                      const SizedBox(height: 4),
                      const Text('• Age: required, valid number, 13-120 range'),
                      const SizedBox(height: 8),
                      Text(
                        'Using sealed class errors for i18n-ready validation',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
