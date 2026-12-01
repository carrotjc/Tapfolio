import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/circle_icon_button.dart';
import '../../theme/stat_chip.dart';
import '../../theme/glass_card.dart';
import '../../theme/initials_avatar.dart';
import '../card/card_format.dart';
import '../card/card_model.dart';

/// The three things you can do from the ⋮ menu.
enum PortfolioAction { view, edit, delete }

/// One portfolio on the dashboard: gradient initials, name,
/// title · organization, small info chips, and a ⋮ menu.
/// Tapping the card itself opens the read-only view.
class PortfolioTile extends StatelessWidget {
  const PortfolioTile({super.key, required this.card, required this.onAction});

  final CardModel card;
  final void Function(PortfolioAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtitle = titleLine(card.title, card.organization);
    final linkCount = card.links.length;

    return GlassCard(
      child: InkWell(
        onTap: () => onAction(PortfolioAction.view),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(name: card.fullName, size: 52),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.fullName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (linkCount > 0)
                          StatChip(
                            icon: Icons.link,
                            label:
                                '$linkCount ${linkCount == 1 ? 'link' : 'links'}',
                          ),
                        if (card.updatedAt != null)
                          StatChip(
                            icon: Icons.schedule,
                            label: 'Updated ${formatDate(card.updatedAt!)}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<PortfolioAction>(
                tooltip: 'Options',
                // Same round see-through look as the other top-bar buttons.
                style: CircleIconButton.styleOf(context),
                icon: const Icon(Icons.more_horiz),
                onSelected: onAction,
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: PortfolioAction.view,
                    child: ListTile(
                      leading: Icon(Icons.visibility_outlined),
                      title: Text('View'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: PortfolioAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                    ),
                  ),
                  // Red, because it cannot be undone.
                  PopupMenuItem(
                    value: PortfolioAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline, color: scheme.error),
                      title: Text(
                        'Delete',
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
