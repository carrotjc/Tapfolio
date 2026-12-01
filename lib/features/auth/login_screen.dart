import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_messages.dart';
import '../../app_config.dart';
import '../../app_routes.dart';
import '../../theme/brand_button.dart';
import 'auth_form_layout.dart';
import 'auth_provider.dart';
import 'auth_service.dart';
import 'auth_validators.dart';
import 'fake_auth_service.dart';
import 'password_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AuthProvider>().signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      // No Navigator call here: AuthGate sees the new user and shows Home.
      messenger.showMessage('Signed in successfully.');
    } on AuthException catch (error) {
      messenger.showMessage(error.message);
    }
  }

  /// Demo mode only: fills in the demo account so testing is one tap.
  void _fillDemoAccount() {
    _emailController.text = FakeAuthService.demoEmail;
    _passwordController.text = FakeAuthService.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return AuthFormLayout(
      title: 'Welcome back',
      subtitle: 'Sign in to manage your NFC portfolios.',
      formKey: _formKey,
      fields: [
        if (useFakeData) ...[
          _DemoBanner(onUse: isLoading ? null : _fillDemoAccount),
          const SizedBox(height: 24),
        ],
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
          autofillHints: const [AutofillHints.password],
          onFieldSubmitted: (_) => isLoading ? null : _submit(),
          validator: validateLoginPassword,
        ),
        const SizedBox(height: 28),
        BrandButton(label: 'Sign in', isLoading: isLoading, onPressed: _submit),
      ],
      footer: [
        // Wrap (not Row): moves the button to a new line on narrow screens
        // instead of overflowing.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('New to Tapfolio?'),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.register),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Quiet outlined note that explains demo mode, with a button that fills
/// in the demo account.
class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.onUse});

  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(12),
      ),
      // Wrap: the button moves under the text on narrow screens.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.science_outlined, color: scheme.primary, size: 18),
              const SizedBox(width: 8),
              // Flexible: wraps to a 2nd line instead of overflowing.
              Flexible(
                child: Text(
                  'Demo mode · fake data',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          TextButton(onPressed: onUse, child: const Text('Use demo account')),
        ],
      ),
    );
  }
}
