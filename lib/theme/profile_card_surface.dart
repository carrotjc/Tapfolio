import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'tapfolio_logo.dart';

/// The "digital profile card" look: a raised panel lit by a soft
/// blue glow in the lower right, with the small Tapfolio symbol in the
/// top-right corner, like a physical card with a logo.
///
/// Used for the profile card in the read-only view and the live preview in
/// the form, so both look exactly alike.
class ProfileCardSurface extends StatelessWidget {
  const ProfileCardSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Same glass look as GlassCard (dark) / white card (light), with an
    // extra blue glow in the lower right, like light hitting the card.
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.glassBorder : AppColors.lightBorder,
        ),
        color: isDark ? AppColors.glassFill : Colors.white,
        gradient: RadialGradient(
          center: const Alignment(1.0, 1.1),
          radius: 1.3,
          colors: [
            AppColors.glowBlue.withValues(alpha: isDark ? 0.40 : 0.16),
            AppColors.electricBlue.withValues(alpha: isDark ? 0.12 : 0.06),
            isDark ? AppColors.glassFill : Colors.white,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        // Give the content the card's full width, so it is centered in the
        // card (not just as wide as its longest line).
        fit: StackFit.passthrough,
        children: [
          const Positioned(
            top: 16,
            right: 16,
            child: ExcludeSemantics(child: TapfolioMark(size: 28)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: child,
          ),
        ],
      ),
    );
  }
}
