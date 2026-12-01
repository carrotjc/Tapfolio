import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A small pill with an optional icon and a short text, for little facts
/// like "2 links", "Updated 2 Nov 2026" or "2 portfolios".
///
/// [highlight] = blue tint, for the one chip that should stand out.
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.label,
    this.icon,
    this.highlight = false,
  });

  final String label;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final Color fill;
    final Color border;
    final Color text;
    if (highlight) {
      fill = scheme.primary.withValues(alpha: 0.14);
      border = scheme.primary.withValues(alpha: 0.40);
      text = isDark ? const Color(0xFF8FB0FF) : scheme.primary;
    } else {
      fill = isDark
          ? AppColors.glassFill
          : AppColors.midnightNavy.withValues(alpha: 0.05);
      border = isDark ? AppColors.glassBorder : Colors.transparent;
      text = scheme.onSurface.withValues(alpha: 0.7);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: text),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: text,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
