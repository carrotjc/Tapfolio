import 'package:flutter/material.dart';

import '../../theme/circle_icon_button.dart';
import '../../theme/tapfolio_logo.dart';

/// Shared page layout for login and register, following the design:
/// logo, a bold heading, a short line under it, then the pill-shaped form
/// directly on the glowing background (no box around it).
///
/// One centered column on every screen size, never wider than 420 px, and
/// scrollable (small phones, keyboard open).
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.formKey,
    required this.fields,
    this.footer = const [],
  });

  final String title;
  final String subtitle;
  final GlobalKey<FormState> formKey;

  /// The form fields and the main button.
  final List<Widget> fields;

  /// Under the form (for example "Create an account").
  final List<Widget> footer;

  /// Helper for the screens: a prefix icon with extra space on the left,
  /// so it sits inside the rounded end of the pill like in the design.
  static Widget fieldIcon(IconData icon) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
    child: Icon(icon, size: 22),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // Empty app bar: shows a back arrow on Register, nothing on Login.
      appBar: AppBar(leading: const CircleBackButton(), leadingWidth: 68),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: TapfolioWordmark(height: 44),
                  ),
                  const SizedBox(height: 48),
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.85,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: fields,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Question? Link" line under the form, e.g. "New to Tapfolio? Create an
/// account". The link is blue and underlined, like in the design.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.linkText,
    required this.onPressed,
  });

  final String question;
  final String linkText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Wrap (not Row): the link moves to a new line on narrow screens
    // instead of overflowing.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 40),
          ),
          child: Text(
            linkText,
            style: TextStyle(
              color: scheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
