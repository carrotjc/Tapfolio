import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_spacing.dart';
import '../../theme/circle_icon_button.dart';
import '../../theme/glass_card.dart';
import '../../app_config.dart';
import '../../app_messages.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_service.dart';
import '../card/card_repository.dart';
import '../../theme/initials_avatar.dart';
import '../../theme/tapfolio_logo.dart';
import '../../theme/theme_controller.dart';

/// Settings: account (email + sign out), app mode, and about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout),
        title: const Text('Sign out?'),
        content: const Text(
          'You will need your email and password to sign in '
          'again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<AuthProvider>().signOut();
      // Settings sits on top of AuthGate, which now shows Login.
      // Close everything above it so the user lands on Login.
      navigator.popUntil((route) => route.isFirst);
      messenger.showMessage('Signed out.');
    } on AuthException catch (error) {
      messenger.showMessage(error.message);
    } catch (_) {
      // Any other problem (should not happen, but never fail silently).
      messenger.showMessage('Something went wrong. Please try again.');
    }
  }

  void _showHowItWorks(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('How Tapfolio works'),
        content: const Text(
          '1. Scan a blank NFC sticker and fill in your portfolio.\n\n'
          '2. Tapfolio saves it online and writes a link to the sticker. '
          'The sticker stores only that link.\n\n'
          '3. Anyone who taps the sticker with their phone opens your '
          'portfolio page. They do not need the app.\n\n'
          '4. Edit or delete your portfolios any time from the dashboard. '
          'Only you can change them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final scheme = Theme.of(context).colorScheme;
    // Demo = fake data in memory; Online = saved in Cloud Firestore.
    final isDemo = context.read<CardRepository>().isDemo;

    return Scaffold(
      appBar: AppBar(
        leading: const CircleBackButton(),
        leadingWidth: 68,
        title: const Text('Settings'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              const _SectionTitle('Account'),
              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      leading: InitialsAvatar(
                        name: auth.user?.email ?? '?',
                        size: 44,
                      ),
                      title: Text(auth.user?.email ?? 'Not signed in'),
                      subtitle: const Text('Signed in with email'),
                    ),
                    const Divider(height: 1, indent: 72),
                    ListTile(
                      leading: _RowIcon(Icons.logout, scheme.error),
                      title: Text(
                        'Sign out',
                        style: TextStyle(color: scheme.error),
                      ),
                      // Small spinner while signing out, so the user sees
                      // that something is happening.
                      trailing: auth.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      enabled: !auth.isLoading,
                      onTap: () => _signOut(context),
                    ),
                  ],
                ),
              ),
              const _SectionTitle('Appearance'),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  // Narrow phones: words only (with icons the words would
                  // break onto two lines).
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final showIcons = constraints.maxWidth >= 360;
                      Icon? icon(IconData data) =>
                          showIcons ? Icon(data) : null;
                      return SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: icon(Icons.dark_mode_outlined),
                              label: const Text('Dark'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: icon(Icons.light_mode_outlined),
                              label: const Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: icon(Icons.brightness_auto_outlined),
                              label: const Text('System'),
                            ),
                          ],
                          selected: {context.watch<ThemeController>().mode},
                          // The choice is applied right away and remembered.
                          onSelectionChanged: (selection) => context
                              .read<ThemeController>()
                              .setMode(selection.first),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const _SectionTitle('App'),
              GlassCard(
                child: ListTile(
                  leading: _RowIcon(
                    isDemo ? Icons.science_outlined : Icons.cloud_done_outlined,
                    scheme.primary,
                  ),
                  title: Text(isDemo ? 'Demo mode' : 'Online'),
                  subtitle: Text(
                    isDemo
                        ? 'Fake data on this device. Changes reset when the '
                              'app restarts.'
                        : 'Your portfolios are saved in the cloud.',
                  ),
                ),
              ),
              const _SectionTitle('About'),
              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: _RowIcon(Icons.help_outline, scheme.primary),
                      title: const Text('How Tapfolio works'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showHowItWorks(context),
                    ),
                    const Divider(height: 1, indent: 72),
                    ListTile(
                      leading: _RowIcon(Icons.info_outline, scheme.primary),
                      title: const Text('About Tapfolio'),
                      subtitle: const Text('Version $appVersion'),
                      trailing: const Icon(Icons.chevron_right),
                      // Flutter's built-in about box, with a Licenses page.
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'Tapfolio',
                        applicationVersion: 'Version $appVersion',
                        applicationIcon: const TapfolioAppIcon(size: 48),
                        children: const [
                          SizedBox(height: 8),
                          Text('Your portfolio on an NFC sticker.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded square with a tinted icon, at the start of each row.
class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
