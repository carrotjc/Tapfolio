import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_messages.dart';
import '../../theme/brand_button.dart';
import 'auth_form_layout.dart';
import 'auth_provider.dart';
import 'auth_service.dart';
import 'auth_validators.dart';
import 'password_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<AuthProvider>().createAccount(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      messenger.showMessage('Account created. Welcome!');
      // This screen sits on top of AuthGate. AuthGate already switched to
      // Home, so we just go back down to it.
      navigator.popUntil((route) => route.isFirst);
    } on AuthException catch (error) {
      messenger.showMessage(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return AuthFormLayout(
      title: 'Create your account',
      subtitle: 'One account for all your NFC portfolios.',
      formKey: _formKey,
      fields: [
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.mail_outline),
          ),
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: validateEmail,
        ),
        const SizedBox(height: 16),
        PasswordField(
          controller: _passwordController,
          label: 'Password',
          helperText: 'At least 6 characters',
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          validator: validateNewPassword,
        ),
        const SizedBox(height: 16),
        PasswordField(
          controller: _confirmController,
          label: 'Confirm password',
          onFieldSubmitted: (_) => isLoading ? null : _submit(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Type the password again.';
            }
            if (value != _passwordController.text) {
              return 'Passwords do not match.';
            }
            return null;
          },
        ),
        const SizedBox(height: 28),
        BrandButton(
          label: 'Create account',
          isLoading: isLoading,
          onPressed: _submit,
        ),
      ],
      footer: [
        // Wrap (not Row): moves the button to a new line on narrow screens
        // instead of overflowing.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Already have an account?'),
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Sign in'),
            ),
          ],
        ),
      ],
    );
  }
}
