import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A round 44 px icon button with a see-through fill, used for back,
/// settings and menu buttons in the top bars.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;

  /// Read by screen readers (and shown on long press).
  final String tooltip;
  final VoidCallback? onPressed;

  static const size = 44.0;

  /// The look, shared with [CircleBackButton] and the ⋮ menu buttons.
  static ButtonStyle styleOf(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return IconButton.styleFrom(
      fixedSize: const Size.square(size),
      minimumSize: const Size.square(size),
      padding: EdgeInsets.zero,
      iconSize: 20,
      foregroundColor: theme.colorScheme.onSurface,
      // Dark: glass. Light: a white disc with a hairline border.
      backgroundColor: isDark ? AppColors.glassButton : Colors.white,
      side: BorderSide(
        color: isDark ? AppColors.glassBorder : AppColors.lightBorder,
      ),
      shape: const CircleBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: styleOf(context),
      icon: Icon(icon),
    );
  }
}

/// The back arrow in the same round style. It is Flutter's own BackButton
/// inside, so it still respects "Discard changes?" (PopScope) and tests can
/// find it. Shows nothing on a screen that cannot go back (like Login).
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Navigator.of(context).canPop()) return const SizedBox.shrink();
    return Center(child: BackButton(style: CircleIconButton.styleOf(context)));
  }
}
