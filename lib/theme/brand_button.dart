import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme.dart';

/// The main call-to-action button: electric blue fading into violet, with
/// a soft blue glow. Use it for the ONE most important action on a screen
/// (Sign in, Create portfolio, Save changes...). Other buttons stay plain.
///
/// It is a normal FilledButton underneath, so keyboard, focus and screen
/// readers work the same as any button.
class BrandButton extends StatelessWidget {
  const BrandButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;

  /// Null = disabled (greyed out).
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Shows a spinner instead of the label and ignores taps.
  final bool isLoading;

  static const gradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.electricBlue, Color(0xFF4A58F8)],
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Active = can be pressed, or busy (keeps its colors while loading).
    final active = onPressed != null || isLoading;

    final content = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    return DecoratedBox(
      // The glow sits outside the button, under it.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.30),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        clipBehavior: Clip.antiAlias, // keeps the gradient inside the corners
        style:
            FilledButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: active
                  ? Colors.white
                  : scheme.onSurface.withValues(alpha: 0.38),
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: active
                  ? Colors.transparent
                  : scheme.surfaceContainerHigh,
              shadowColor: Colors.transparent,
            ).copyWith(
              // Paints the gradient behind the label (only when active).
              backgroundBuilder: (context, states, child) => active
                  ? DecoratedBox(
                      decoration: const BoxDecoration(gradient: gradient),
                      child: child,
                    )
                  : child!,
            ),
        child: content,
      ),
    );
  }
}
