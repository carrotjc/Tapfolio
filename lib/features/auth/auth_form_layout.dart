import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/tapfolio_logo.dart';

/// Shared page layout for login and register.
///
/// - Phones / narrow windows: one column. Wordmark at the top left, a big
///   heading, then the form directly on the background (no box around it).
/// - Wide windows (900 px and more, e.g. Chrome on a laptop): two columns.
///   A brand panel on the left, the same form on the right.
///
/// Scrollable (small phones, keyboard open) and never too wide to read.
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

  static const wideBreakpoint = 900.0;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= wideBreakpoint;

    final form = _FormColumn(
      title: title,
      subtitle: subtitle,
      formKey: formKey,
      fields: fields,
      footer: footer,
      showWordmark: !isWide, // the brand panel already shows it
    );

    return Scaffold(
      // Empty app bar: shows a back arrow on Register, nothing on Login.
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: isWide
            ? Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                child: Row(
                  children: [
                    const Expanded(child: _BrandPanel()),
                    const SizedBox(width: 48),
                    Expanded(child: Center(child: form)),
                  ],
                ),
              )
            : Center(child: form),
      ),
    );
  }
}

/// Heading + form + footer, scrollable, at most 420 px wide.
class _FormColumn extends StatelessWidget {
  const _FormColumn({
    required this.title,
    required this.subtitle,
    required this.formKey,
    required this.fields,
    required this.footer,
    required this.showWordmark,
  });

  final String title;
  final String subtitle;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final List<Widget> footer;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showWordmark) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: TapfolioWordmark(height: 40),
              ),
              const SizedBox(height: 40),
            ],
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: fields,
              ),
            ),
            const SizedBox(height: 16),
            ...footer,
          ],
        ),
      ),
    );
  }
}

/// Left side on wide screens: big symbol, tagline and 3 short benefits,
/// on a softly lit navy panel.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant),
        gradient: RadialGradient(
          center: const Alignment(0.9, 1.0),
          radius: 1.2,
          colors: [
            AppColors.electricViolet.withValues(alpha: 0.30),
            AppColors.electricBlue.withValues(alpha: 0.10),
            scheme.surfaceContainerLow,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
      // Centered, and scrollable if the window is short.
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const TapfolioWordmark(height: 44),
              const SizedBox(height: 56),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Your portfolio,\n'),
                    TextSpan(
                      text: 'one tap away.',
                      style: TextStyle(color: scheme.primary),
                    ),
                  ],
                ),
                style: theme.textTheme.displaySmall?.copyWith(height: 1.15),
              ),
              const SizedBox(height: 16),
              Text(
                'Put your profile, contacts and links on an NFC sticker. '
                'Anyone can open it with a tap.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              const _Benefit(Icons.nfc_rounded, 'Tap a sticker to share'),
              const _Benefit(Icons.public, 'No app needed to view'),
              const _Benefit(Icons.lock_outline, 'Only you can edit yours'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}
