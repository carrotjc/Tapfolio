import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app_messages.dart';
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

  /// Where "Remember me" keeps the email on the phone.
  static const rememberedEmailKey = 'rememberedEmail';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// "Remember me": if an email was saved last time, fill it in.
  /// (Staying signed in is automatic; this only saves typing the email.)
  Future<void> _loadRememberedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(LoginScreen.rememberedEmailKey);
      if (email == null || !mounted) return;
      setState(() {
        _emailController.text = email;
        _rememberMe = true;
      });
    } catch (_) {
      // No storage available: the screen simply starts empty.
    }
  }

  /// Saves the email if "Remember me" is ticked, otherwise forgets it.
  Future<void> _saveRememberedEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString(LoginScreen.rememberedEmailKey, email);
      } else {
        await prefs.remove(LoginScreen.rememberedEmailKey);
      }
    } catch (_) {
      // Not saving the email is harmless.
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final email = _emailController.text.trim();
    try {
      await context.read<AuthProvider>().signIn(
        email: email,
        password: _passwordController.text,
      );
      await _saveRememberedEmail(email);
      // No Navigator call here: AuthGate sees the new user and shows Home.
      messenger.showMessage('Signed in successfully.');
    } on AuthException catch (error) {
      messenger.showMessage(error.message);
    } catch (_) {
      // Any other problem (should not happen, but never fail silently).
      messenger.showMessage('Something went wrong. Please try again.');
    }
  }

  /// "Forgot password?": asks for the email, then sends a reset link.
  Future<void> _forgotPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) =>
          _ResetPasswordDialog(initialEmail: _emailController.text.trim()),
    );
    if (email == null || !mounted) return; // cancelled

    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AuthProvider>().sendPasswordReset(email: email);
      if (!mounted) return;
      messenger.showMessage(
        context.read<AuthProvider>().isDemo
            ? 'Demo mode: a reset link would be sent to $email.'
            : 'Reset link sent to $email. Check your inbox.',
      );
    } on AuthException catch (error) {
      messenger.showMessage(error.message);
    } catch (_) {
      // Any other problem (should not happen, but never fail silently).
      messenger.showMessage('Something went wrong. Please try again.');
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
    final scheme = Theme.of(context).colorScheme;

    return AuthFormLayout(
      title: 'Your portfolio is one tap away.',
      subtitle: 'Sign in to manage your NFC portfolios.',
      formKey: _formKey,
      fields: [
        if (context.read<AuthProvider>().isDemo) ...[
          _DemoBanner(onUse: isLoading ? null : _fillDemoAccount),
          const SizedBox(height: 20),
        ],
        TextFormField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Email',
            prefixIcon: AuthFormLayout.fieldIcon(Icons.mail_outline),
          ),
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: validateEmail,
        ),
        const SizedBox(height: 18),
        PasswordField(
          controller: _passwordController,
          label: 'Password',
          autofillHints: const [AutofillHints.password],
          onFieldSubmitted: (_) => isLoading ? null : _submit(),
          validator: validateLoginPassword,
        ),
        const SizedBox(height: 12),
        // Remember me (left) and Forgot password? (right).
        // Wrap: on very narrow screens the link moves under the checkbox.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _rememberMe = !_rememberMe),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 32,
                    height: 40,
                    child: Checkbox(
                      value: _rememberMe,
                      visualDensity: VisualDensity.compact,
                      onChanged: (value) =>
                          setState(() => _rememberMe = value ?? false),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Remember me'),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            TextButton(
              onPressed: isLoading ? null : _forgotPassword,
              style: TextButton.styleFrom(
                foregroundColor: scheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Forgot password?'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        BrandButton(label: 'Login', isLoading: isLoading, onPressed: _submit),
      ],
      footer: [
        AuthFooterLink(
          question: 'New to Tapfolio?',
          linkText: 'Create an account',
          onPressed: isLoading
              ? null
              : () => Navigator.pushNamed(context, AppRoutes.register),
        ),
      ],
    );
  }
}

/// Asks for the email that should get the password reset link.
/// Closes with the email, or with nothing when cancelled.
class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.lock_reset),
      title: const Text('Reset your password'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your account email. We will send you a link to choose '
              'a new password.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: AuthFormLayout.fieldIcon(Icons.mail_outline),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: validateEmail,
              onFieldSubmitted: (_) => _send(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _send, child: const Text('Send link')),
      ],
    );
  }
}

/// Small pill that explains demo mode, with a button that fills in the demo
/// account.
class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.onUse});

  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(30),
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
