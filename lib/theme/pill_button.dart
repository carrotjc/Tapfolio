import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The main action button outside the login screen:
/// a white pill with dark text, plus a dark round button with a ↗ arrow
/// next to it. Both parts do the same thing.
///
/// [secondary] = a see-through pill with a thin border and no arrow, for a
/// less important action next to the main one.
///
/// It is one button for screen readers (the label is read once).
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.secondary = false,
  });

  final String label;

  /// Null = disabled (faded).
  final VoidCallback? onPressed;

  /// Shows a spinner instead of the label and ignores taps.
  final bool isLoading;
  final bool secondary;

  static const height = 56.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final enabled = onPressed != null && !isLoading;
    final textStyle = theme.textTheme.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    if (secondary) {
      return SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: enabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            shape: const StadiumBorder(),
            backgroundColor: isDark
                ? AppColors.glassFill
                : AppColors.midnightNavy.withValues(alpha: 0.04),
            side: BorderSide(
              color: isDark ? AppColors.glassBorder : AppColors.lightOutline,
            ),
            textStyle: textStyle,
          ),
          child: _label(Colors.transparent),
        ),
      );
    }

    // Colors: white pill + dark circle. While busy, the colors stay;
    // when disabled, everything fades.
    final faded = onPressed == null && !isLoading;
    final pillColor = faded
        ? theme.colorScheme.onSurface.withValues(alpha: 0.10)
        : Colors.white;
    final textColor = faded
        ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
        : AppColors.midnightNavy;
    final circleColor = faded
        ? theme.colorScheme.onSurface.withValues(alpha: 0.10)
        : (isDark ? AppColors.inkCircle : AppColors.midnightNavy);

    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                // Light mode: a soft shadow so the white pill shows on the
                // pale background.
                boxShadow: isDark || faded
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.midnightNavy.withValues(alpha: 0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: FilledButton(
                onPressed: enabled ? onPressed : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(height),
                  shape: const StadiumBorder(),
                  backgroundColor: pillColor,
                  foregroundColor: textColor,
                  disabledBackgroundColor: pillColor,
                  disabledForegroundColor: textColor,
                  textStyle: textStyle,
                ),
                child: _label(AppColors.midnightNavy),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // The arrow circle: same action, hidden from screen readers so
          // the button is not announced twice.
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: height,
              child: IconButton(
                onPressed: enabled ? onPressed : null,
                style: IconButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: circleColor,
                  disabledBackgroundColor: circleColor,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: faded
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                      : Colors.white,
                  side: isDark && !faded
                      ? const BorderSide(color: AppColors.glassBorder)
                      : null,
                ),
                icon: const Icon(Icons.north_east, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The text, or a spinner while busy.
  Widget _label(Color spinnerColor) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: secondary ? null : spinnerColor,
        ),
      );
    }
    return Text(label, overflow: TextOverflow.ellipsis);
  }
}
