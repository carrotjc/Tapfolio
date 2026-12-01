import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A card that looks like frosted glass.
///
/// - Dark mode: see-through white (7%) with a thin white border (12%),
///   and the background behind it softly blurred.
/// - Light mode: glass doesn't show on a pale background, so it is a plain
///   white card with a soft shadow instead.
///
/// Tap effects (InkWell) inside work, and are kept inside the corners.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 28,
    this.blur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Blur what is behind the card (dark mode only). Turn it off for many
  /// cards in a long list if scrolling gets slow.
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);

    // Material: lets InkWell ripples inside the card show up.
    Widget content = Material(
      type: MaterialType.transparency,
      child: Padding(padding: padding, child: child),
    );

    if (isDark) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: shape,
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: content,
      );
      if (blur) {
        content = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: content,
        );
      }
      return ClipRRect(borderRadius: shape, child: content);
    }

    // Light mode: white with a soft, wide shadow.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: AppColors.midnightNavy.withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: shape, child: content),
    );
  }
}
