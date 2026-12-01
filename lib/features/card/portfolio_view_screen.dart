import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app_messages.dart';
import '../../app_routes.dart';
import '../../theme/bottom_action_bar.dart';
import '../../theme/brand_button.dart';
import '../../theme/initials_avatar.dart';
import '../../theme/profile_card_surface.dart';
import '../auth/auth_provider.dart';
import 'card_format.dart';
import 'card_model.dart';

/// Read-only view of one portfolio, shown as a digital profile card.
///
/// Opened from the dashboard (my own portfolio) and from the scan screen
/// (maybe someone else's). The Edit button only appears when the signed-in
/// user is the owner. Tapping a detail copies it.
///
/// The card is passed through the route:
///   Navigator.pushNamed(context, AppRoutes.portfolioView, arguments: card)
class PortfolioViewScreen extends StatefulWidget {
  const PortfolioViewScreen({super.key, required this.card});

  final CardModel card;

  @override
  State<PortfolioViewScreen> createState() => _PortfolioViewScreenState();
}

class _PortfolioViewScreenState extends State<PortfolioViewScreen> {
  /// Stored in the state so it can be replaced after editing.
  late CardModel _card = widget.card;

  Future<void> _copy(String label, String value) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger.showMessage('$label copied.');
  }

  /// Opens the edit form. The form returns the saved card, so this screen
  /// can show the new values right away.
  Future<void> _edit() async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.portfolioForm,
      arguments: _card,
    );
    if (saved is CardModel && mounted) {
      setState(() => _card = saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final myId = context.watch<AuthProvider>().user?.id;
    final isMine = myId != null && myId == _card.ownerId;

    // Only the contact details that were filled in.
    final contacts = [
      if (_card.email.isNotEmpty) (Icons.mail_outline, 'Email', _card.email),
      if (_card.phone.isNotEmpty) (Icons.phone_outlined, 'Phone', _card.phone),
      if (_card.website.isNotEmpty) (Icons.language, 'Website', _card.website),
    ];

    // The extra links, with the titles the owner chose (same row format).
    final links = [
      for (final link in _card.links) (Icons.link, link.title, link.url),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Portfolio')),
      // Only the owner gets the Edit button, fixed at the bottom.
      bottomNavigationBar: isMine
          ? BottomActionBar(
              child: BrandButton(
                label: 'Edit portfolio',
                icon: Icons.edit_outlined,
                onPressed: _edit,
              ),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _ProfileCard(card: _card, isMine: isMine),
              if (_card.bio.isNotEmpty) ...[
                const _SectionTitle('About'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_card.bio, style: theme.textTheme.bodyLarge),
                  ),
                ),
              ],
              if (contacts.isNotEmpty) ...[
                const _SectionTitle('Contact'),
                _DetailsCard(rows: contacts, onTap: _copy),
              ],
              if (links.isNotEmpty) ...[
                const _SectionTitle('Links'),
                // The owner's own title (e.g. "GitHub") is the main line.
                _DetailsCard(rows: links, onTap: _copy, labelFirst: true),
              ],
              const _SectionTitle('Sticker link'),
              _DetailsCard(
                rows: [
                  (
                    Icons.nfc_rounded,
                    'Opens the public page, no app needed',
                    _card.publicUrl,
                  ),
                ],
                onTap: (_, value) => _copy('Link', value),
              ),
              if (_card.updatedAt != null) ...[
                const SizedBox(height: 20),
                Text(
                  'Last updated ${formatDate(_card.updatedAt!)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The digital profile card: big gradient initials, name,
/// title · organization, and who owns it.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.card, required this.isMine});

  final CardModel card;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = titleLine(card.title, card.organization);

    return ProfileCardSurface(
      child: Column(
        children: [
          InitialsAvatar(name: card.fullName, size: 88),
          const SizedBox(height: 20),
          Text(
            card.fullName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          _OwnerBadge(isMine: isMine),
        ],
      ),
    );
  }
}

/// "Your portfolio" (blue) or "View only" (neutral) pill.
class _OwnerBadge extends StatelessWidget {
  const _OwnerBadge({required this.isMine});

  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = isMine ? scheme.primary : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMine ? Icons.verified_user_outlined : Icons.visibility_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            isMine ? 'Your portfolio' : 'View only',
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A card with one row per detail: tinted icon, value, label, copy icon.
/// Used for "Contact", "Links" and "Sticker link".
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.rows,
    required this.onTap,
    this.labelFirst = false,
  });

  final List<(IconData, String, String)> rows; // (icon, label, value)
  final void Function(String label, String value) onTap;

  /// true: label big, value small (links). false: value big (contact).
  final bool labelFirst;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 72),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              shape: const RoundedRectangleBorder(),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(rows[i].$1, size: 20, color: scheme.primary),
              ),
              title: Text(labelFirst ? rows[i].$2 : rows[i].$3),
              subtitle: Text(labelFirst ? rows[i].$3 : rows[i].$2),
              trailing: Icon(
                Icons.copy_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              onTap: () => onTap(rows[i].$2, rows[i].$3),
            ),
          ],
        ],
      ),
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
