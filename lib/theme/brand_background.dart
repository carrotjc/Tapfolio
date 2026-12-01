import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The brand background: the theme's base color with one soft blue/violet
/// glow at the top, like light coming from above.
///
/// Used behind the main screens. It is only a decoration: put the screen's
/// content in [child].
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Softer glow in light mode so text stays easy to read.
    final strength = isDark ? 1.0 : 0.45;

    // Two layers on purpose: Flutter ignores a box's `color` when the same
    // box also has a `gradient`. So: solid base color first, glow on top.
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.4, -1.25),
            radius: 1.3,
            colors: [
              AppColors.electricBlue.withValues(alpha: 0.28 * strength),
              AppColors.electricViolet.withValues(alpha: 0.10 * strength),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
        child: child,
      ),
    );
  }
}
