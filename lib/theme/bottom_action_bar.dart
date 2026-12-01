import 'package:flutter/material.dart';

/// A bar fixed to the bottom of a screen that holds the screen's main
/// button (for example "Save changes"). The button stays visible while the
/// content scrolls, and pop-up messages appear above it instead of over it.
///
/// Use it as `Scaffold(bottomNavigationBar: BottomActionBar(child: ...))`.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        // Slightly see-through, with a thin line separating it from the
        // content scrolling underneath.
        color: scheme.surface.withValues(alpha: 0.94),
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
