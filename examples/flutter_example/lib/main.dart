import 'package:flutter/material.dart';
import 'package:formix_flutter/formix_flutter.dart';
import 'package:formix_validators/formix_validators.dart';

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
      home: const ExampleSelectionPage(),
    );
  }
}

// ============================================================================
// Example Selection Page
// ============================================================================

class ExampleSelectionPage extends StatelessWidget {
  const ExampleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formix Examples'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ExampleCard(
            title: 'Simple Login Form',
            description: 'Basic form with email and password validation',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SimpleLoginPage()),
            ),
          ),
          const SizedBox(height: 12),
          _ExampleCard(
            title: 'Registration Form',
            description: 'Complete registration with password confirmation',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegistrationPage()),
            ),
          ),
          const SizedBox(height: 12),
          _ExampleCard(
            title: 'Custom Error Types',
            description: 'Using sealed classes for i18n-ready errors',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CustomErrorsPage()),
            ),
          ),
          const SizedBox(height: 12),
          _ExampleCard(
            title: 'Real-time Validation',
            description: 'Validation with caching for performance',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RealTimeValidationPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ExampleCard({
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}

// ============================================================================
// Example 1: Simple Login Form
// ============================================================================

class SimpleLoginPage extends StatefulWidget {
  const SimpleLoginPage({super.key});

  @override
  State<SimpleLoginPage> createState() => _SimpleLoginPageState();
}

class _SimpleLoginPageState extends State<SimpleLoginPage> {
  final _formKey = GlobalKey<FormState>();

  // Define validators as static for reuse
  static final _emailValidator = Validate.all<String, String>([
    StringRules.required(error: 'Email is required'),
    StringRules.email(error: 'Please enter a valid email'),
  ]);

  static final _passwordValidator = Validate.all<String, String>([
    StringRules.required(error: 'Password is required'),
    StringRules.minLength(6, error: 'Password must be at least 6 characters'),
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simple Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: _emailValidator.toFieldValidator(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
                validator: _passwordValidator.toFieldValidator(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

// ============================================================================
// Example 2: Registration Form with Password Confirmation
// ============================================================================

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  // Validators
  static final _usernameValidator = Validate.all<String, String>([
    StringRules.required(error: 'Username is required'),
    StringRules.minLength(3, error: 'Username must be at least 3 characters'),
    StringRules.maxLength(20, error: 'Username must be at most 20 characters'),
    StringRules.alphanumeric(
        error: 'Username can only contain letters and numbers'),
  ]);

  static final _emailValidator = Validate.all<String, String>([
    StringRules.required(error: 'Email is required'),
    StringRules.email(error: 'Please enter a valid email'),
  ]);

  // Use allCollect to show all password requirements
  static final _passwordValidator = Validate.allCollect<String, String>([
    StringRules.required(error: 'Password is required'),
    StringRules.minLength(8, error: 'At least 8 characters'),
    StringRules.hasUppercase(error: 'At least one uppercase letter'),
    StringRules.hasLowercase(error: 'At least one lowercase letter'),
    StringRules.hasDigit(error: 'At least one number'),
  ]);

  // Dynamic validator that depends on password field
  Formix<String, String> get _confirmPasswordValidator {
    return Validate.all<String, String>([
      StringRules.required(error: 'Please confirm your password'),
      StringRules.equals(
        _passwordController.text,
        error: 'Passwords do not match',
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registration')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person),
                  helperText: '3-20 alphanumeric characters',
                ),
                validator: _usernameValidator.toFieldValidator(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: _emailValidator.toFieldValidator(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  helperText: '8+ chars, uppercase, lowercase, number',
                ),
                obscureText: true,
                validator: _passwordValidator.toFieldValidator(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: true,
                validator: _confirmPasswordValidator.toFieldValidator(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }
}

// ============================================================================
// Example 3: Custom Error Types (i18n-ready pattern)
// ============================================================================

// Define error types as sealed classes
sealed class EmailError {
  const EmailError();
}

class EmailRequired extends EmailError {
  const EmailRequired();
}

class EmailInvalidFormat extends EmailError {
  const EmailInvalidFormat();
}

class EmailTooLong extends EmailError {
  final int maxLength;
  const EmailTooLong(this.maxLength);
}

// Error formatter (easy to localize)
String formatEmailError(EmailError error) {
  return switch (error) {
    EmailRequired() => 'Email address is required',
    EmailInvalidFormat() => 'Please enter a valid email address',
    EmailTooLong(:final maxLength) =>
      'Email must be $maxLength characters or less',
  };
}

class CustomErrorsPage extends StatefulWidget {
  const CustomErrorsPage({super.key});

  @override
  State<CustomErrorsPage> createState() => _CustomErrorsPageState();
}

class _CustomErrorsPageState extends State<CustomErrorsPage> {
  final _formKey = GlobalKey<FormState>();

  // Validator with custom error types
  static final _emailValidator = Validate.all<String, EmailError>([
    StringRules.required(error: const EmailRequired()),
    StringRules.email(error: const EmailInvalidFormat()),
    StringRules.maxLength(255, error: const EmailTooLong(255)),
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Error Types')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'This example demonstrates using sealed classes for errors, '
                'which is perfect for internationalization (i18n).',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                // Use formatter to convert error types to strings
                validator: _emailValidator.toFieldValidator(
                  formatter: formatEmailError,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: const Text('Submit'),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How it works:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text('1. Define error types as sealed classes'),
                      Text('2. Errors can carry data (like maxLength)'),
                      Text('3. Format errors to strings for display'),
                      Text('4. Easy to swap formatters for different locales'),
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

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Valid!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

// ============================================================================
// Example 4: Real-time Validation with Caching
// ============================================================================

class RealTimeValidationPage extends StatefulWidget {
  const RealTimeValidationPage({super.key});

  @override
  State<RealTimeValidationPage> createState() => _RealTimeValidationPageState();
}

class _RealTimeValidationPageState extends State<RealTimeValidationPage> {
  final _formKey = GlobalKey<FormState>();
  int _validationCount = 0;

  // Use .cached() for single-value caching (perfect for form fields)
  // This avoids redundant validation when the same value is validated multiple times
  late final _emailValidator = Validate.all<String, String>([
    StringRules.required(error: 'Email is required'),
    StringRules.email(error: 'Invalid email format'),
  ]).cached();

  // Use .lruCached() for multi-value caching (perfect for search/autocomplete)
  // This caches recent values, so backspace operations hit the cache
  late final _searchValidator = Validate.all<String, String>([
    StringRules.minLength(2, error: 'At least 2 characters'),
    StringRules.maxLength(50, error: 'Too long'),
  ]).lruCached(maxSize: 20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Real-time Validation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Validation calls (without caching this would be higher):',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_validationCount',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Single-value cache (.cached())',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text(
                'Same value validated multiple times? Returns cached result instantly.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  setState(() => _validationCount++);
                  return _emailValidator.toFieldValidator()(value);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'LRU cache (.lruCached())',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text(
                'Type "hello", then backspace. Cache hits on backspace!',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Search',
                  prefixIcon: Icon(Icons.search),
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  setState(() => _validationCount++);
                  return _searchValidator.toFieldValidator()(value);
                },
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _validationCount = 0;
                    _emailValidator.invalidate();
                    _searchValidator.clear();
                  });
                },
                child: const Text('Reset Counter & Cache'),
              ),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Why caching matters:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text('• Expensive regex validation'),
                      Text('• Multiple rebuilds with same value'),
                      Text('• User backspacing (LRU cache shines here)'),
                      Text('• Autocomplete with recent searches'),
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
